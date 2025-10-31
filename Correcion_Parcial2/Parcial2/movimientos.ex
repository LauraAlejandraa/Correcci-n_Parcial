defmodule Movimiento do
  defstruct codigo: "", tipo: "", cantidad: 0, fecha: ""

  # 2A. Leer archivo movimientos.csv
  def leer_csv(nombre_archivo) do
    case File.read(nombre_archivo) do
      {:ok, contenido} ->
        lineas = String.split(contenido, "\n", trim: true)
        movimientos = parsear_lineas(lineas, [])
        {:ok, movimientos}

      {:error, razon} ->
        {:error, razon}
    end
  end



  # Parsear líneas recursivamente de forma recrsiva
  defp parsear_lineas([], acc), do: Enum.reverse(acc)

  defp parsear_lineas([linea | resto], acc) do
    case String.split(String.trim(linea), ",") do
      [codigo, tipo, cantidad_str, fecha] ->
        with {cantidad, ""} <- Integer.parse(cantidad_str) do
          mov = %Movimiento{codigo: codigo, tipo: tipo, cantidad: cantidad, fecha: fecha}
          parsear_lineas(resto, [mov | acc])
        else
          _ -> parsear_lineas(resto, acc)
        end

      _ -> parsear_lineas(resto, acc)
    end
  end


  # 2A. Aplicar movimientos al stock de piezas y actualzar la lista
  def aplicar_movimientos(piezas, movimientos) do
    actualizar(piezas, movimientos, [])
  end

  defp actualizar(piezas, [], acc), do: Enum.reverse(acc)

  defp actualizar([], _movs, acc), do: Enum.reverse(acc)

  defp actualizar([pieza | resto], movimientos, acc) do
    nuevos_movs = Enum.filter(movimientos, fn %Movimiento{codigo: c} -> c == pieza.codigo end)
    nuevo_stock = aplicar_sobre_stock(pieza.stock, nuevos_movs)
    nueva_pieza = %{pieza | stock: nuevo_stock}
    actualizar(resto, movimientos, [nueva_pieza | acc])
  end

  defp aplicar_sobre_stock(stock, []), do: stock

  defp aplicar_sobre_stock(stock, [%Movimiento{tipo: tipo, cantidad: cant} | resto]) do
    nuevo_stock =
      case tipo do
        "ENTRADA" -> stock + cant
        "SALIDA" -> stock - cant
        _ -> stock
      end

    aplicar_sobre_stock(nuevo_stock, resto)
  end

  # Guardar inventario actualizado
  def escribir_csv(piezas, nombre_archivo) do
    contenido =
      Enum.map(piezas, fn %Pieza{codigo: c, nombre: n, valor: v, unidad: u, stock: s} ->
        "#{c},#{n},#{v},#{u},#{s}\n"
      end)
      |> Enum.join()

    File.write(nombre_archivo, contenido)
  end


  # 2B. Función principal para actualizar y persistir inventario
  def actualizar_inventario(archivo_piezas, archivo_movimientos) do
    with {:ok, piezas} <- Pieza.leer_csv(archivo_piezas),
          {:ok, movimientos} <- leer_csv(archivo_movimientos) do

      inventario_actual = aplicar_movimientos(piezas, movimientos)

      # Guardar resultado en inventario_actual.csv
      escribir_csv(inventario_actual, "inventario_actual.csv")

      IO.puts("Inventario actualizado y guardado en inventario_actual.csv")
      {:ok, inventario_actual}

    else
      {:error, razon} ->
        IO.puts("Error: #{razon}")
        {:error, razon}
    end
  end


end
