defmodule ChurchAdmin.Dev.Parity.Difference do
  @moduledoc """
  One way twin B (Ash) differs from twin A (Hasura) or from the snapshot, as
  every parity rule reports it: `rule` names the rule, `subject` the table,
  root, query case or command, `kind` what differs, `key` the row or field and
  `user` the actor (empty when the rule has none); `detail` shows both sides.
  """

  @enforce_keys [:rule, :subject, :kind]
  defstruct [:rule, :subject, :kind, key: "", user: "", detail: ""]

  @type t :: %__MODULE__{
          rule: String.t(),
          subject: String.t(),
          kind: String.t(),
          key: String.t(),
          user: String.t(),
          detail: String.t()
        }
end
