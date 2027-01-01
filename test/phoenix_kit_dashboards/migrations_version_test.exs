defmodule PhoenixKitDashboards.MigrationsVersionTest do
  @moduledoc """
  How the chain reads its installed version, through core's
  `PhoenixKit.Migrations.ModuleChain`: a missing table, each marker form, and a
  table without a marker. These are the answers the module's own reader gave
  before it moved to core, so an installed site reads the same version.
  """
  use PhoenixKitDashboards.DataCase, async: false

  alias PhoenixKit.Migrations.ModuleChain.UnreadableError
  alias PhoenixKitDashboards.Migrations, as: Chain

  defmodule FailingRepo do
    @moduledoc false
    # What a repo answers when the catalog query fails.
    def query(_sql, _params, _opts), do: {:error, %RuntimeError{message: "connection refused"}}
  end

  defmodule ExitingRepo do
    @moduledoc false
    # What a repo does when its pool is gone.
    def query(_sql, _params, _opts), do: exit(:noproc)
  end

  @prefix "pk_mc_version_test"
  @table "phoenix_kit_dashboards"

  setup do
    Repo.query!("CREATE SCHEMA #{@prefix}")
    :ok
  end

  defp create_version_table(comment) do
    Repo.query!("CREATE TABLE #{@prefix}.#{@table} (id integer)")

    if comment do
      Repo.query!("COMMENT ON TABLE #{@prefix}.#{@table} IS '#{comment}'")
    end
  end

  test "a schema without the version table reads 0" do
    assert Chain.migrated_version_runtime(prefix: @prefix) == 0
    assert Chain.migrated_version_runtime(%{prefix: @prefix}) == 0
  end

  for {comment, expected} <- [
        {nil, 0},
        {"pkd_schema:1", 1},
        {"pkd_schema:0", 0},
        {"pkd_schema:-1", 0},
        {"pkd_schema:1 ", 0},
        {"1", 0},
        {"not a version", 0}
      ] do
    test "a version table commented #{inspect(comment)} reads #{expected}" do
      create_version_table(unquote(comment))
      assert Chain.migrated_version_runtime(prefix: @prefix) == unquote(expected)
    end
  end

  test "the test database's own install reads the current version" do
    assert Chain.migrated_version_runtime() == Chain.current_version()
  end

  # `mix phoenix_kit.update` answers 0 with a migration from version 1, so a
  # read that failed must never look like "not installed".
  for repo <- [FailingRepo, ExitingRepo] do
    test "a catalog that cannot be read raises instead of reading 0 (#{inspect(repo)})" do
      previous = Application.fetch_env!(:phoenix_kit, :repo)
      on_exit(fn -> Application.put_env(:phoenix_kit, :repo, previous) end)
      Application.put_env(:phoenix_kit, :repo, unquote(repo))

      assert_raise UnreadableError, fn -> Chain.migrated_version_runtime() end
    end
  end

  test "an invalid prefix raises instead of reading 0" do
    assert_raise ArgumentError, fn -> Chain.migrated_version_runtime(prefix: "bad prefix") end
  end
end
