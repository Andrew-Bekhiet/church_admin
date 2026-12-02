defmodule ChurchAdmin.Authz.Checks.HumanUser do
  @moduledoc """
  Filter check: the user at relationship `path` (the checked user itself
  without one) is a human account. Automated accounts are read-only, as
  master's Hasura rules made them.

      forbid_unless ChurchAdmin.Authz.Checks.HumanUser
      forbid_unless {ChurchAdmin.Authz.Checks.HumanUser, path: :user}
  """

  use Ash.Policy.FilterCheck

  import Ash.Expr

  alias ChurchAdmin.Accounts.User

  @impl Ash.Policy.Check
  def describe(opts) do
    case opts[:path] do
      nil -> "the user is a human account"
      path -> "#{Enum.join(List.wrap(path), ".")} is a human account"
    end
  end

  @impl Ash.Policy.FilterCheck
  def filter(_actor, _context, opts) do
    human = expr(user_type == ^User.human_user_type())

    case opts[:path] do
      nil -> human
      path -> path |> List.wrap() |> Ash.Query.Exists.new(human)
    end
  end
end
