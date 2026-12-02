defmodule ChurchAdmin.People.Person.Validations.LinkedUserIsHuman do
  @moduledoc """
  The user the person is linked to once written, if any, is a human
  account, or the write fails with `person/user-link-not-permitted`. Master's
  Hasura check held this on every person update, whether or not it changed
  the link, so a person an automated account holds can only be unlinked. The
  system actor writes freely.
  """

  use Ash.Resource.Validation

  import Ash.Expr

  alias ChurchAdmin.Accounts.User
  alias ChurchAdmin.Authz.Actor
  alias ChurchAdmin.Errors.{Codes, DomainError}

  @impl Ash.Resource.Validation
  def validate(_changeset, _opts, %{actor: %Actor{system?: true}}), do: :ok

  def validate(changeset, _opts, _context) do
    case Ash.Changeset.get_attribute(changeset, :uid) do
      nil -> :ok
      uid -> if human?(uid), do: :ok, else: not_permitted()
    end
  end

  defp human?(uid) do
    User
    |> Ash.Query.do_filter(expr(uid == ^uid and user_type == ^User.human_user_type()))
    |> Ash.exists?(authorize?: false)
  end

  defp not_permitted,
    do:
      {:error,
       DomainError.exception(code: Codes.person_user_link_not_permitted(), fields: [:uid])}
end
