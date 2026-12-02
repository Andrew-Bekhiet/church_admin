ExUnit.start(exclude: [:emulator])
ChurchAdmin.BaselineRows.restore!()
Ecto.Adapters.SQL.Sandbox.mode(ChurchAdmin.Repo, :manual)
