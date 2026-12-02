defmodule ChurchAdmin.Attendance.FingerprintSync.PunchAge do
  @moduledoc """
  Whether a punch is recent enough to record: at most ten days old, and at
  most five minutes ahead of the server's clock, which tolerates a terminal
  clock running slightly fast.
  """

  @future_punch_tolerance_seconds 5 * 60
  @oldest_accepted_punch_age_seconds 10 * 24 * 60 * 60

  @type t :: :accepted | :too_old | :in_future

  @spec punch_age_at(DateTime.t(), DateTime.t()) :: t()
  def punch_age_at(punched_at, now) do
    seconds_since_punch = DateTime.diff(now, punched_at, :microsecond) / 1_000_000

    cond do
      seconds_since_punch < -@future_punch_tolerance_seconds -> :in_future
      seconds_since_punch > @oldest_accepted_punch_age_seconds -> :too_old
      true -> :accepted
    end
  end
end
