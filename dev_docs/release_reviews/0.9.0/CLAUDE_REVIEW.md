# Pre-release review: everything since 0.8.0 (Claude)

Scope: `git diff 0.8.0..HEAD` — PR #17 (db_connection security floor), PR #18
(Leaf editor CSP nonces) and the direct commits on `main`: the core floor raise
to 3.5.0 (`3595ef3`), the inline-`<style>` CSP nonces (`c4ff74f`) and the
dependency/lock upgrades. PRs #17 and #18 already carry CODEX and MISTRAL
reviews; this one reads the release as a whole.

Reviewed against installed core 3.10.0 / Leaf 0.13.10 / LiveView 1.2.15, and
against the core FLOOR, 3.5.0 (Hex tarball, `PHOENIX_KIT_PATH` override in a
scratch copy). See "Verification" below.

## Findings

### IMPROVEMENT - HIGH — CHANGELOG omitted the release's requirement changes

The `Unreleased` section listed only the CSP fixes. It did not mention that the
core requirement moved from `>= 2.65.0` to `>= 3.5.0` — a host on core
2.65–3.4 can no longer resolve this release — nor the new direct
`db_connection >= 2.10.3` requirement. It even said "the core requirement is
unchanged (`>= 3.5.0 and < 4.0.0`)", true only relative to the previous
Unreleased edit, not to 0.8.0.

**Fixed:** added a `### Changed` section with both requirements (and the
older-core fallbacks the floor raise removed, plus `js_sources/0`'s new
`@impl`), and reworded the CSP bullet. Because the floor raise drops supported
cores, the next version is a minor bump (0.9.0), not a patch.

### IMPROVEMENT - MEDIUM — duplicated embed-identity helper

`3595ef3` reduced both `Web.Helpers.assign_embed_identity/2` and a private
copy in `ProjectDashboardLive` to the same three lines around core's
`assign_embedded_current_user/2`. Two copies of the "only when no scope is
assigned yet" rule can drift.

**Fixed:** `ProjectDashboardLive` calls `Helpers.assign_embed_identity/2`, as
`AdminHomeLive` already did; the private copy and its `WebAuth` alias are gone.

### IMPROVEMENT - MEDIUM — `AdminHomeLive`'s CSP `on_mount` was untested

`c4ff74f` added `on_mount PhoenixKitDashboards.Web.CSP` to both embedded views
but only `ProjectDashboardLive` got a test; `AdminHomeLive` had no test file at
all, so removing its hook would have passed the suite.

**Fixed:** new `test/web/admin_home_live_test.exs` — an empty place renders no
board, and a board placed for everyone renders its `<style>` with the nonce
handed over in the embed session (or without one on a core before 3.10.0).
Mutation-checked: commenting out the `on_mount` fails it. AGENTS.md's CSP
section lists both embedded-view tests.

### NITPICK — stale "the published core has no such module" comments

`Web.CSP`'s comment on `apply/3` and the fallback branch of the
`ProjectDashboardLive` nonce test said the *published* core lacks
`PhoenixKitWeb.CSP`. Core 3.10.0 (published 2026-11-28) has it; what lacks it
is a core below 3.10.0, which the 3.5.0 floor still admits.

**Fixed:** both now say "a core before 3.10.0", and the moduledoc names the
version. The feature detection itself stays: raising the floor to 3.10.0 just
to call core directly would cut off every host on 3.5–3.9 for no behavioural
gain.

## Checked and found sound

- **Floor 3.5.0 really carries what the de-feature-detected code calls:**
  `PhoenixKitWeb.Users.Auth.assign_embedded_current_user/2`,
  `Settings.get_editor_mode/0`, `ModuleDiscovery.discover_external_modules/0`,
  `ModuleRegistry.all_modules/0` / `get_by_key/1`,
  `Scope.has_module_access?/2`, and the `js_sources/0`, `file_references/0`,
  `expected_schema/0` callbacks (so the `@impl`s compile). Grepped in the 3.5.0
  tarball, then confirmed by compiling and testing against it (below).
- **Leaf under the floor:** core 3.5.0 admits Leaf only up to `~> 0.11.0`,
  which has no `style_nonce`. Rendering through `<.live_component module={Leaf}>`
  (not `<.leaf_editor>`) is what keeps that compiling under
  `--warnings-as-errors`; `builder_live_csp_test.exs` skips its nonce assertion
  visibly there.
- **`Web.CSP.on_mount/4`** delegates to core's `on_mount(:default, …)`, which
  returns `{:cont, socket}` and only touches the process dictionary — safe to
  run before `mount/3` in both embedded views.
- **`db_connection` as a direct requirement** (no `only:`/`optional:`) is the
  only way the floor reaches a host's resolution; correct as written.
- Registry/Slots/ModuleStats: dropping the `Code.ensure_loaded?` probes kept
  every `rescue` (access checks still fail closed, enablement still fails open
  in the Registry as before).

## Verification

- `mix test` against core 3.10.0 / Leaf 0.13.10: 437 tests, 0 failures
  (integration included).
- Against the floor, core 3.5.0 / Leaf 0.11.1 (scratch copy, its own scratch
  database): `MIX_ENV=test mix compile --force --warnings-as-errors` clean;
  `mix test` 437 tests, 0 failures, 2 skipped — the nonce assertions that need
  `PhoenixKitWeb.CSP` / Leaf's `style_nonce`, skipped as designed.
- `mix precommit` clean (dialyzer's 3 hits are the existing
  `.dialyzer_ignore.exs` entries).

## Addendum — core floor raised to 3.10.0 (same day, at the maintainer's request)

The requirement is now `>= 3.10.0 and < 4.0.0`. 3.10.0 is the first core with
`PhoenixKitWeb.CSP`, so the feature detection discussed in the NITPICK above
is gone: `Web.CSP` calls `PhoenixKitWeb.CSP.nonce/1` and `on_mount/4`
directly (no `apply/3`), the embedded-view nonce tests assert the nonce
unconditionally, and `builder_live_csp_test.exs` skips only on a Leaf without
`style_nonce` — core 3.10.0 still admits Leaf back to 0.4.1, so the
`<.live_component module={Leaf}>` form and that skip stay. The 3.5.0 floor
verification above is superseded; `core_pin_conformance_test.exs` now rejects
3.5.0–3.9.9.
