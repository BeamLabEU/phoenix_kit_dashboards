# PR #18 — Fix Leaf editor rendered without the page's CSP nonces

- **Author:** timujinne
- **Merged as:** `d5cb777` (merge `ea37e9c`)
- **Reviewer:** Claude (post-merge, reviewed 2026-12-11)
- **Files:** `web/builder_components.ex`, `web/csp.ex`, `AGENTS.md`,
  `test/csp_inline_tags_test.exs`, `test/web/builder_live_csp_test.exs`, `mix.lock`.

## Summary

The one Leaf render (the `:text` widget setting in the builder's settings
modal) passes `script_nonce` and `style_nonce` from `Web.CSP`, as
`<.live_component module={Leaf}>`. A source lint and a rendered test guard it.

## Findings

None of my own. Codex's and Mistral's findings are fixed (`ea37e9c`,
`b87619a`). Their checks were made against core 3.10.0 and Leaf 0.13.7; both
have moved since, and `Web.CSP` now calls core directly (`c4c58d6`), so I
re-checked the claims that depend on a version against today's lock
(core 3.11.0, Leaf 0.15.0):

- **Leaf 0.15.0 still declares both attributes** (`deps/leaf/lib/leaf.ex`,
  `script_nonce` and `style_nonce`), so the nonce test runs here and is not
  skipped.
- **"Core's floor admits older Leaf releases" is still true.** Core 3.10.0
  requires Leaf `~> 0.4.1 or … or ~> 0.12.0 or ~> 0.13.5`, so a host on the
  floor may run a Leaf without `style_nonce`, and the `<.live_component>` form
  is still needed. Core 3.11.0 requires `~> 0.14`; once this module's floor is
  3.11.0 the caveat, the per-test skip and the comment at the render site can
  all go.
- **Core 3.11.0's `PhoenixKitWeb.CSP` exports what the wrapper calls**
  (`nonce/1`, `on_mount/4`), and the test's `live_session/1`.
- **The nonce is read in the right process.** `nonce/1` reads the calling
  process's nonces, and every caller is a template rendered in a LiveView
  process that restored them: the routed views through `use PhoenixKitWeb,
  :live_view`, the two embedded ones through `on_mount
  PhoenixKitDashboards.Web.CSP`. The lint pins the embedded count at two.
- **The lint's Leaf pattern** matches the one render in `lib/`, and its
  mention count equals its render count, so a new call form cannot slip past.

Verified by the three CSP suites in the full run recorded in
`../19-edit-page-heading/CLAUDE_REVIEW.md`.
