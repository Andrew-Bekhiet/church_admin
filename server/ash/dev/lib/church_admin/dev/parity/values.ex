defmodule ChurchAdmin.Dev.Parity.Values do
  @moduledoc """
  Puts a value Hasura returned as JSON and the value Ash read for the same
  field into one comparable form: timestamps as UTC microseconds, enum atoms
  as strings, numbers as decimals, geometries as GeoJSON without the `crs`
  member Hasura adds.
  """

  @spec normalize(term()) :: term()
  def normalize(nil), do: nil
  def normalize(value) when is_boolean(value), do: value
  def normalize(%DateTime{} = value), do: {:timestamp, DateTime.to_unix(value, :microsecond)}

  def normalize(%NaiveDateTime{} = value),
    do: {:naive, value |> NaiveDateTime.truncate(:microsecond) |> NaiveDateTime.to_iso8601()}

  def normalize(%Date{} = value), do: {:date, Date.to_iso8601(value)}

  def normalize(%Time{} = value),
    do: {:time, value |> Time.truncate(:second) |> Time.to_iso8601()}

  def normalize(%Decimal{} = value), do: {:number, Decimal.normalize(value)}

  def normalize(value) when is_number(value),
    do: {:number, value |> to_decimal() |> Decimal.normalize()}

  def normalize(value) when is_atom(value), do: value |> Atom.to_string() |> normalize()

  def normalize(%struct{} = geometry)
      when struct in [Geo.Point, Geo.Polygon, Geo.LineString, Geo.MultiPolygon],
      do: geometry |> Geo.JSON.encode!() |> normalize()

  def normalize(%{"type" => _, "coordinates" => _} = geo_json),
    do: {:geometry, geo_json |> Map.take(["type", "coordinates"]) |> normalize_map()}

  def normalize(value) when is_map(value) and not is_struct(value), do: normalize_map(value)
  def normalize(value) when is_list(value), do: Enum.map(value, &normalize/1)
  def normalize(value) when is_binary(value), do: normalize_string(value)
  def normalize(value), do: {:other, inspect(value)}

  defp normalize_map(map),
    do: Map.new(map, fn {key, value} -> {to_string(key), normalize(value)} end)

  defp normalize_string(value) do
    with {:error, _} <- DateTime.from_iso8601(value),
         {:error, _} <- NaiveDateTime.from_iso8601(value),
         {:error, _} <- Date.from_iso8601(value),
         {:error, _} <- Time.from_iso8601(value) do
      value
    else
      {:ok, %DateTime{} = datetime, _offset} -> normalize(datetime)
      {:ok, other} -> normalize(other)
    end
  end

  defp to_decimal(value) when is_integer(value), do: Decimal.new(value)
  defp to_decimal(value) when is_float(value), do: Decimal.from_float(value)
end
