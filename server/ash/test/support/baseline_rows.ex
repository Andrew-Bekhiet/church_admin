defmodule ChurchAdmin.BaselineRows do
  @moduledoc """
  Rows the baseline migrations insert, which a test that truncates their
  table puts back afterwards: the fingerprint bot, the automated account
  master's 1795131796587 creates. `restore_sql/0` is idempotent, so the test
  run also heals a database an older run truncated.
  """

  def restore_sql do
    """
    insert into auth.users_data (name, auth_id, user_type)
    select 'بصمة الحضور', 'non-human:fingerprint_bot', 'fingerprint_bot'
    where not exists (select 1 from auth.users_data where user_type = 'fingerprint_bot')
    """
  end

  def restore!, do: Ecto.Adapters.SQL.query!(ChurchAdmin.Repo, restore_sql(), [])
end
