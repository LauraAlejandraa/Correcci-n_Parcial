defmodule ComplejoB do
  # Caso base
  def f(n) when n <= 1, do: n + 2

  # Si n es par
  def f(n) when rem(n, 2) == 0 do
    f(n - 1) - rem(n, 3) + f(div(n, 2))
  end

  # Si n es impar y mayor que 1
  def f(n) do
    g(n - 2, rem(n, 4))
  end

  # Función auxiliar g/2
  defp g(a, 0), do: f(a - 1)
  defp g(a, r), do: f(a) * (r + 1)
end

# Llamada principal (Punto que da resultado final = 96)
IO.puts("Resultado final: #{ComplejoB.f(7)}")
