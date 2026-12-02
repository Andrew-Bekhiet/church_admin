defmodule Mix.Tasks.ChurchAdmin.AdoptHasuraDatabase do
  @shortdoc "Hands a Hasura-migrated database over to Ash and migrates it"
  @moduledoc """
  Records the Hasura migrations of the configured database as Ash's baseline
  migrations and applies every later migration; see
  `ChurchAdmin.Release.adopt_hasura_database/0`. A release runs
  `bin/church_admin eval 'ChurchAdmin.Release.adopt_hasura_database()'`.

      mix church_admin.adopt_hasura_database
  """

  use Mix.Task

  @impl Mix.Task
  def run(_args) do
    Mix.Task.run("app.config")

    case ChurchAdmin.Release.adopt_hasura_database() do
      :ok -> Mix.shell().info("adopted and migrated")
      {:error, reason} -> Mix.raise("Not adopted: #{reason}")
    end
  end
end
