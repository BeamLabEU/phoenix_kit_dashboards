# PR #18 — Leaf editor rendered with the page's CSP nonces: review record

**Author:** Tymofii Shapovalov (timujinne)
**Reviewer:** Mistral Vibe
**Status:** Merged (commit `d5cb777`, merged in `ea37e9c`; related direct commit `c4ff74f`
adds the style nonces on the module's own inline tags and the lint test)
**Date:** 2026-12-01

## What the PR does

The one Leaf render in the module — the `:text` widget setting in the builder's settings
modal (`BuilderComponents.settings_field/1`) — now passes `script_nonce` and `style_nonce`
from the new `PhoenixKitDashboards.Web.CSP`, rendered as `<.live_component module={Leaf}>`
so an older Leaf ignores `style_nonce` without a compile warning. `Web.CSP` feature-detects
core's `PhoenixKitWeb.CSP` (`Code.ensure_loaded?` + `function_exported?`, reached only via
`apply/3`), so the core floor stays at 3.5.0. The embedded views (`AdminHomeLive`,
`ProjectDashboardLive`) restore the nonces from their embed session with
`on_mount PhoenixKitDashboards.Web.CSP`. `test/csp_inline_tags_test.exs` lints lib/ and the
hook bundle for un-nonced inline tags, inline handlers, and Leaf renders missing the nonces;
`test/web/builder_live_csp_test.exs` renders the editor with and without nonces.

## Verified sound (checked against the installed deps, not just the diff)

- Core 3.10.0's `PhoenixKitWeb.CSP` exports exactly what `Web.CSP` calls: `nonce/1`,
  `on_mount/4` (arg ignored, so forwarding `:default` is safe), `nested_session/1`.
- Leaf 0.13.7 declares `attr :script_nonce, :string` (default `""`) and
  `attr :style_nonce, :string` (default `nil`) on the live component — both pass cleanly
  through `<.live_component module={Leaf}>`.
- `<.live_component>` compiles to a call to `Phoenix.LiveView.Helpers.live_component/1`,
  so the target component's attrs are NOT verified at compile time — the "older Leaf ignores
  `style_nonce` without a warning" claim holds (a `<.leaf_editor>` call would go through
  `__verify__` and warn, which is why the live-component form is required).
- All four inline `<style>` blocks in lib/ carry the nonce; no inline event handler and no
  un-nonced `<script>` exists in lib/ (only doc prose matches). The hook bundle creates no
  `<style>`/`<script>` and no `eval`; its `innerHTML` use copies an existing widget node
  (attributes, nonces included), which a nonce-only policy permits.
- Core's embedders (`layout_wrapper.ex`, admin `dashboard.ex`) do pass
  `PhoenixKitWeb.CSP.nested_session/1`, so the embedded views' `on_mount` has something to
  restore.

## Findings

- **NITPICK — the skip in `builder_live_csp_test.exs` looked module-wide but is not, and
  must stay that way.** `if @missing != [], do: @tag(skip: …)` sits before the first `test`
  and, because ExUnit consumes `@tag` into the next test only (`@moduletag` is the
  module-wide form), it tags just the nonce-carrying test; the no-nonce backwards-compat
  test at the bottom always runs — on the floor versions (old core / old Leaf) that is
  exactly where it matters. Added a comment saying so, so nobody "tidies" it into
  `@moduletag` and silently drops that coverage.
- **NITPICK — the CHANGELOG documented only half of the CSP change.** The `Unreleased`
  section (from `c4ff74f`) covered the style nonces but not PR #18's Leaf `script_nonce` /
  `style_nonce`, the more security-relevant half under a nonce-only `script-src`. Added the
  missing bullet.
- CODEX's earlier finding (a neighbouring attribute could satisfy the nonce pattern) was
  already fixed in `ea37e9c`; re-checked the regexes in `csp_inline_tags_test.exs` — the
  `both_nonces?/1` checks bind to their own attribute, and the block-form case is asserted.

## Verification

- `MIX_ENV=test mix test` — 435 tests, 0 failures (includes the three CSP suites: 38 tests
  across `csp_inline_tags_test.exs`, `builder_live_csp_test.exs`,
  `project_dashboard_live_test.exs`).
- `mix format --check-formatted`, `mix compile --force --warnings-as-errors`,
  `mix credo --strict` (990 mods/funs, no issues), dialyzer — all green.
