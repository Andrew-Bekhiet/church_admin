defmodule ChurchAdmin.Attendance.FingerprintSync.PunchesRequest do
  @moduledoc """
  The body the BioTime poller posts: `biotimeServerLocalTime` and up to 500
  `punches`. The body is rejected whole when its outline is wrong; a punch
  that cannot be read is skipped on its own and counted as malformed.
  """

  require Logger

  alias ChurchAdmin.Attendance.FingerprintSync.CairoWallClock

  @max_punches_per_request 500
  @local_date_time ~r/\A(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2})(?:(:\d{2}(?:\.\d+)?)Z?)?\z/
  @biotime_punch_time ~r/\A\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\z/

  @type t :: %{biotime_server_local_time: String.t(), punches: [term()]}
  @type punch :: %{
          employee_code: String.t(),
          punched_at: DateTime.t(),
          terminal_serial: String.t()
        }

  @spec parse(term()) :: {:ok, t()} | :error
  def parse(%{"biotimeServerLocalTime" => local_time, "punches" => punches})
      when is_binary(local_time) and is_list(punches) do
    if local_date_time?(local_time) and length(punches) <= @max_punches_per_request,
      do: {:ok, %{biotime_server_local_time: local_time, punches: punches}},
      else: :error
  end

  def parse(_body), do: :error

  defp local_date_time?(local_time) do
    case Regex.run(@local_date_time, local_time, capture: :all_but_first) do
      [date, hours_and_minutes | seconds] ->
        match?({:ok, _date}, Date.from_iso8601(date)) and
          match?({:ok, _time}, Time.from_iso8601(hours_and_minutes <> seconds_or_zero(seconds)))

      nil ->
        false
    end
  end

  defp seconds_or_zero([seconds]) when seconds != "", do: seconds
  defp seconds_or_zero(_no_seconds), do: ":00"

  @doc "The punches that read as a BioTime punch, in their order, at the earliest instant their Cairo time shows."
  @spec well_formed_punches([term()]) :: [punch()]
  def well_formed_punches(punches) do
    readable = Enum.flat_map(punches, &readable_punch/1)
    instants = readable |> Enum.map(& &1.punched_at) |> CairoWallClock.earliest_instants_at()

    readable
    |> Enum.zip(instants)
    |> Enum.map(fn {punch, instant} -> %{punch | punched_at: instant} end)
  end

  defp readable_punch(
         %{
           "employeeCode" => employee_code,
           "punchedAtCairoTime" => punched_at,
           "terminalSerial" => terminal_serial
         } = punch
       )
       when is_binary(employee_code) and is_binary(punched_at) and is_binary(terminal_serial) do
    with employee_code when employee_code != "" <- String.trim(employee_code),
         true <- Regex.match?(@biotime_punch_time, punched_at),
         {:ok, wall_clock} <- NaiveDateTime.from_iso8601(punched_at) do
      [%{employee_code: employee_code, punched_at: wall_clock, terminal_serial: terminal_serial}]
    else
      _malformed -> skip_malformed(punch)
    end
  end

  defp readable_punch(punch), do: skip_malformed(punch)

  defp skip_malformed(punch) do
    Logger.warning("Skipped a malformed punch: #{inspect(punch)}")
    []
  end
end
