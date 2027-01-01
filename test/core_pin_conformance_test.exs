defmodule PhoenixKitDashboards.CorePinConformanceTest do
  use ExUnit.Case, async: true

  @moduledoc """
  Guards the `:phoenix_kit` requirement against being re-narrowed to a single
  core MINOR, against a floor that is lower than the API this module calls,
  and against a local path override reaching a commit.

  The trap is the three-segment form: `~> 3.10.x` expands to
  `>= 3.10.x and < 3.11.0`, so no 3.11 or later core satisfies it. The
  breakage lands on CONSUMERS, never here — a host depending on both this
  module and a newer core minor gets an unsolvable dependency set and
  `mix deps.get` fails outright, with no degraded mode. Nothing else in this
  repo's own test run would notice, which is why the check is a test rather
  than a convention.

  The requirement is `>= 3.15.0 and < 4.0.0`. 3.15.0 is the first core with
  `PhoenixKit.Migrations.ModuleChain` (which `Migrations` reads its version
  through), `PhoenixKit.Utils.Date.strftime/3` (the widgets' dates) and
  `leaf >= 0.18.3` (the settings editor's `document_key`). It also has
  `PhoenixKitWeb.PageHeading`, the edit form's header.
  Since 3.10.0 core also has `PhoenixKitWeb.CSP`, which
  `PhoenixKitDashboards.Web.CSP` calls directly for the Content-Security-Policy
  nonces, and it carries `Settings.update_setting_with_module/4` (which
  `Placements.write/3` calls), `PhoenixKitWeb.Actor`, `Activity.log/3` and the
  `file_references/0` and `expected_schema/0` callbacks. The ceiling is open
  through every core 3.x.

  ## Raising the floor again

  Whenever this module starts calling a core function newer than 3.15.0, move
  BOTH the `mix.exs` requirement and `@floor` here, and add the version below
  it to `@must_reject`. A floor that lags the API is invisible to every other
  gate in the repo, because the suite runs against the latest core.
  """

  @floor "3.15.0"
  @must_admit ["3.15.0", "3.15.1", "3.16.0", "3.99.9"]
  @must_reject [
    "1.7.236",
    "2.0.0",
    "2.65.0",
    "3.0.0",
    "3.10.0",
    "3.11.0",
    "3.12.0",
    "3.12.9",
    "3.13.0",
    "3.13.9",
    "3.14.0",
    "3.14.1",
    "3.14.9",
    "4.0.0"
  ]

  test "the :phoenix_kit requirement admits every 3.x core from the floor up and nothing else" do
    requirement = core_requirement()

    assert match?({:ok, _parsed}, Version.parse_requirement(requirement)),
           "`:phoenix_kit` requirement #{inspect(requirement)} is not a valid requirement"

    for version <- @must_admit do
      assert Version.match?(version, requirement),
             "`:phoenix_kit` requirement #{inspect(requirement)} rejects core #{version}. " <>
               "A pin that excludes a core minor at or above the floor breaks " <>
               "`mix deps.get` for every host running this module alongside that " <>
               "core. Keep the floor patch-precise and the ceiling open (`>= 3.15.0 and < 4.0.0`)."
    end

    for version <- @must_reject do
      refute Version.match?(version, requirement),
             "`:phoenix_kit` requirement #{inspect(requirement)} admits core #{version}, " <>
               "which is outside the range this module is verified against."
    end
  end

  test "the floor admits its own version and rejects the release below it" do
    requirement = core_requirement()

    assert Version.match?(@floor, requirement),
           "the requirement must admit the floor #{@floor} itself"

    refute Version.match?("3.14.1", requirement),
           "core 3.14.1 lacks `PhoenixKit.Migrations.ModuleChain`, which `Migrations` calls — " <>
             "`mix phoenix_kit.update` would fail on the missing module"
  end

  # Resolution order matters. `Mix.Project.config()` is exact, but it reports the
  # dep as it resolved THIS run — and `pk_dep/3` rewrites it to a `path:` tuple
  # whenever PHOENIX_KIT_PATH is exported, which is the workspace's sanctioned way
  # to run this suite against unreleased core. Reading the committed literal from
  # mix.exs as a fallback keeps the check meaningful under that override instead
  # of failing the documented workflow — and it still fails when a path dep is
  # COMMITTED, because then there is no literal left to find.
  defp core_requirement do
    resolved_requirement() || committed_requirement() ||
      flunk("""
      No version requirement found for `:phoenix_kit`.

      Neither the resolved dep nor mix.exs carries one, which means a `path:`
      dep has been committed. That ships a broken package and breaks every
      other consumer's build — restore the published requirement.
      """)
  end

  defp resolved_requirement do
    Mix.Project.config()
    |> Keyword.get(:deps, [])
    |> Enum.find_value(fn
      {:phoenix_kit, requirement} when is_binary(requirement) -> requirement
      {:phoenix_kit, requirement, _opts} when is_binary(requirement) -> requirement
      _ -> nil
    end)
  end

  # First match wins, matching how every other tool in the workspace reads this
  # pin. Covers both the bare `{:phoenix_kit, "..."}` and the `pk_dep(:phoenix_kit,
  # "...")` forms, since the captured text is identical in each.
  defp committed_requirement do
    case Regex.run(~r/:phoenix_kit,\s*"([^"]+)"/, File.read!("mix.exs")) do
      [_full, requirement] -> requirement
      _ -> nil
    end
  end
end
