defmodule Main do

  # Este es el main donde se ejecutara todo respecto a las
  # piezas y movimientos pedidos en el Parcial2, la pila
  # se encuentra en otro .exs

  def main do

    {:ok, piezas} = Pieza.leer_csv("piezas.csv")
    {:ok, movimientos} = Movimiento.leer_csv("movimientos.csv")


    # ------------------- Punto 1B -----------------
    IO.puts("Piezas con stock menor que 50:")
    IO.inspect(Pieza.contar_stock_menor(piezas, 50))

    # ------------------- Punto 2 -----------------
    piezas_actualizadas = Movimiento.aplicar_movimientos(piezas, movimientos)
    Movimiento.escribir_csv(piezas_actualizadas, "inventario_actual.csv")

    # ------------------- Punto 3 -----------------
    total = contar_unidades_en_rango_fecha(movimientos, "2025-09-01", "2025-09-30")
    IO.puts("Total de unidades movidas en el rango: #{total}")

    # ------------------- Punto 4 -----------------
    IO.inspect(eliminar_duplicados(piezas_actualizadas))
  end

  # Punto 3.
  # Cantidad movida entre fechas (Suma de cantidad de E/S)
  def contar_unidades_en_rango_fecha([], _ini, _fin), do: 0

  def contar_unidades_en_rango_fecha(
        [%Movimiento{fecha: f, cantidad: c} | resto],
        ini,
        fin
      ) do
    if f >= ini and f <= fin do
      c + contar_unidades_en_rango_fecha(resto, ini, fin)
    else
      contar_unidades_en_rango_fecha(resto, ini, fin)
    end
  end




  # Punto 4. Eliminar duplicados preservando el primer orden de
  # aparicion
  
  def eliminar_duplicados(lista), do: eliminar(lista, [])

  defp eliminar([], acc), do: Enum.reverse(acc)

  defp eliminar([%Pieza{codigo: cod} = p | resto], acc) do
    if Enum.any?(acc, fn %Pieza{codigo: c} -> c == cod end) do
      eliminar(resto, acc)
    else
      eliminar(resto, [p | acc])
    end
  end
end

Main.main()
