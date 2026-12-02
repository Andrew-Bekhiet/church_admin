defmodule ChurchAdmin.Authz.Checks.MayRecordServantsAttendanceInMeeting do
  @moduledoc """
  Filter check for a meeting: the actor may record servants' attendance in
  it, through `recordAllServantsAttendance` or a service or group grant that
  allows recording servants and covers the meeting. It is the same
  `ChurchAdmin.Authz.Scope.meeting/2` rule that
  `ChurchAdmin.Authz.Checks.MayRecordAttendance` applies to a servant's
  attendance record.
  """

  use Ash.Policy.FilterCheck

  alias ChurchAdmin.Authz.Scope

  @impl Ash.Policy.Check
  def describe(_opts), do: "the actor may record servants' attendance in the meeting"

  @impl Ash.Policy.FilterCheck
  def filter(actor, _context, _opts), do: Scope.meeting(actor, :record_servants)
end
