# Release review: 0.10.0 (Vibe)

An independent recheck of the 0.10.0 release preparation: the release commit
`b4ce26c` plus everything since the `0.9.0` tag, against
`CLAUDE_REVIEW.md` in this folder. Written so the maintainer can decide about
publishing. Nothing was pushed, published or tagged by this review.

## Verdict

The release content is sound. Every verification claim in `CLAUDE_REVIEW.md`
reproduced independently (gate results below). No release blockers found.
Two pre-existing test-log noise sources were investigated; one fix was tried
and reverted with evidence (finding 1), one is left as a maintainer decision
(finding 2). The release-procedure state at the end lists what still has to
happen before `mix hex.publish`.

## Verified (reproduced independently)

| Claim | Check | Result |
|---|---|---|
| Floor `>= 3.13.0 and < 4.0.0` | `grep -n 'pk_dep(:phoenix_kit' mix.exs`; `test/core_pin_conformance_test.exs` `@floor "3.13.0"`, `@must_reject` covers 3.10.0/3.11.0/3.12.0/3.12.9 | holds |
| Lock matches the floor | `mix.lock`: phoenix_kit 3.13.0, leaf 0.16.0; `deps/phoenix_kit/mix.exs` requires `leaf ~> 0.15` | holds |
| The form's `PageHeading.assign_edit/3` call matches core | `deps/phoenix_kit/lib/phoenix_kit_web/page_heading.ex`: `assign_edit(socket, name, opts \\ [])`, trims, blank → "Untitled" | holds |
| Titles survive core's per-patch clearing | core `auth.ex` `attach_page_heading_reset/1` + `reset_page_heading/3` clear `page_heading`/`page_heading_path` on every `handle_params` after the first; the form assigns them in `handle_params/3` via `load_dashboard/2`, and every save path `push_navigate`s away — no stale-title path | holds |
| Gettext re-extraction | only msgid removed is `Edit %{name}`; 0 fuzzy in `default.pot` and all three `.po` files; `Untitled Dashboard` is still referenced by the save path (`dashboard_form_live.ex:122,144`) and correctly still in the catalogues; `translatable_labels/0` anchors intact and matching `admin_tabs/0` labels | holds |
| CHANGELOG accuracy | core's CHANGELOG: Leaf 0.15 and `PageHeading` both arrived in core **3.12.0**; the 3.13.0 floor is the deliberate floor = tested choice (the lock holds exactly 3.13.0), not a compile necessity — 3.12.0 would technically satisfy the new calls. The entry date follows the repo convention (0.9.0: commit date = entry date) | holds |
| Packaging | `package/0` files exclude `dev_docs/`; version single-sourced in `@version`; the behaviour test asserts `version/0 == Mix.Project.config()[:version]`; README snippet `~> 0.10` | holds |
| No leftover core-API feature detection | every `ensure_loaded?`/`function_exported?` in `lib/` probes a duck-typed provider/widget/slot module or core's `Migrations.Helpers` (`migrations.ex:400`, on purpose) | holds |
| dev_docs layout commits (`3044964`, `90eb2b8`) | no stale references to the old release-report filename; PR #19's `FOLLOW_UP.md` correctly records what the floor raise resolved | holds |
| `mix test` | **438 tests, 0 failures, 0 skipped** (PostgreSQL available, integration included) — matches Claude's count exactly | reproduced |
| `mix precommit` | all stages pass: `compile --force --warnings-as-errors`, `deps.unlock --check-unused`, `hex.audit` ("No retired or security advisory packages found"), `format --check-formatted`, `credo --strict` ("found no issues"), dialyzer "Total errors: 3, Skipped: 3, Unnecessary Skips: 0" (the documented Gettext ignores) | reproduced |

## Findings

### 1. IMPROVEMENT - MEDIUM (pre-existing, not a blocker): 117 "Cache settings unavailable" warnings per full test run — root cause found; the sibling-pattern fix was tried and REVERTED with evidence

- **Symptom.** A full `mix test` run logs 117×
  `Cache settings unavailable: %ArgumentError{message: "unknown registry: PhoenixKit.Cache.Registry"}`.
  Bisected per file: `placements_resolution_test.exs` (83),
  `manage_permission_test.exs` (16), `personal_placement_test.exs` (10),
  `project_dashboard_live_test.exs` (5), `admin_home_live_test.exs` (3) —
  exactly the tests that **write** settings.
- **Root cause (in core, not this repo).** Core's cache READ paths guard the
  log with `compilation_or_test_mode?/0`
  (`deps/phoenix_kit/lib/phoenix_kit/cache/cache.ex:119,131,154,165,191,198,218,225`),
  but the WRITE paths log unconditionally: `put_multiple`, `invalidate`,
  `invalidate_now`, `invalidate_multiple`, `clear`, `clear_by_prefix`,
  `stats`, `warm` (same file, ~lines 400–600). This repo's `test_helper.exs`
  starts `PubSub.Manager` + `ModuleRegistry` but not `PhoenixKit.Cache.Registry`
  / the `:settings` cache, so every settings write logs one warning.
  (`CLAUDE_REVIEW.md` listed this noise as open and wondered whether it
  predated core 3.10; the mechanism above is version-independent.)
- **Fix tried and reverted.** Starting the cache infrastructure in
  `test_helper.exs` — the pattern `phoenix_kit_boards` and
  `phoenix_kit_web_analytics` use — silenced the warnings (117 → 0) but
  broke test determinism: 1 failure in 5 full runs
  (`test/web/builder_live_test.exs:804`, "a crafted add of a widget the scope
  lacks is refused") against 3/3 green baseline runs without the change.
  Mechanism: the settings cache is one shared ETS across all tests; a value
  written inside a test's sandbox transaction survives the rollback in the
  cache. `manage_permission_test.exs` calls `enable_system` twice (writing
  `dashboards_enabled = true`); `builder_live_test`'s `GatedProvider` relies
  on `enabled?/0` reading false — its own comment calls the gate
  "deterministically DENIED" — and a stale cached `true` flips it. The change
  was reverted; `test/test_helper.exs` is byte-identical to the committed
  state.
- **Recommendation.** The correct fix is upstream in core: give the write
  paths the same `compilation_or_test_mode?/0` guard the read paths have.
  That kills the noise with the cache down, preserving the determinism this
  suite currently enjoys (every settings read hits the DB inside the caller's
  own sandbox transaction). If a module ever wants the cache up in tests, it
  must also clear it between tests.

### 2. NITPICK (pre-existing): 10 "redefining module …" warnings at suite start — maintainer decision needed

`elixirc_paths(:test)` compiles `test/support` (`mix.exs:40`), and
`test/test_helper.exs:16-25` additionally `Code.require_file`s every support
file. The compiled modules are already loaded in the VM when the requires
run, hence the warnings. Experiment: with the requires disabled, the full
suite still passes 438/0 with zero redefinition warnings — under this
project's config the requires are redundant in every `mix test` flow (mix
always compiles first). However, the helper comment ("Elixir 1.19 no longer
auto-loads test/support modules — require them explicitly") documents a
deliberate decision, so they were left in place. Either drop the requires
(and the stale comment), or keep them and accept the 10 warnings.

### 3. NITPICK (pre-existing, out of release scope): the form page drifts from the page-layout convention

AGENTS.md "Page layout": an admin page wraps in `max-w-5xl` and carries no
in-page `<h1>` (the admin header already renders `@page_title`).
`dashboards_live.ex:149-150` and `places_live.ex:218-223` follow it with
explicit comments; `dashboard_form_live.ex:264-269` still renders an in-page
`<h1>` ("Dashboard settings" / "New dashboard") in a `max-w-xl` container.
Pre-existing since `f45ffc7`, untouched by this release — recorded so it is
not mistaken for release scope.

### 4. NITPICK: confusing assertion in `test/web/builder_live_test.exs:818-823`

`html = ExUnit.CaptureLog.capture_log(...)` holds captured **log** output, not
HTML, so `assert rendered =~ "not available" or html != ""` means "refused
visibly in the render OR at least one log line was emitted". The second
clause is a weak proxy and the name misleads. (This is the test that flaked
under finding 1's experiment.)

## Still open (agreed with Claude, not blockers)

- The edit-page test reads assigns out of the process via `:sys.get_state`
  (`test/web/dashboards_live_test.exs`) because the harness renders no admin
  header; closing it needs a harness that renders core's
  `LayoutWrapper.app_layout/1`.
- The counter-check "compile against a core 3.11 checkout" was not run (by
  Claude or here). The pin test plus core's CHANGELOG (PageHeading added in
  3.12.0) make a too-low floor impossible for 3.10–3.12, and the suite runs
  against exactly the locked 3.13.0.

## Release-procedure state (for the maintainer)

- Local `main` is 3 commits ahead of `origin/main`: the release commit
  `b4ce26c` plus the two dev_docs layout commits (`3044964`, `90eb2b8`).
  Per AGENTS.md "Versioning & releases": push and verify the push landed,
  **then** `mix hex.publish`, **then** tag `0.10.0` (bare-number form,
  matching `0.9.0`), then `gh release` if the repo does those. Tags are
  immutable pointers: never tag before the push has landed and the publish
  has succeeded.
- The CHANGELOG entry date (2026-12-20) follows the repo convention (release
  commit date, as 0.9.0 did); no redate needed.
- This review pushed, published and tagged nothing.

## How to recheck

```bash
git show b4ce26c --stat                     # the release commit
git diff 0.9.0..HEAD -- lib test mix.exs    # all code changes since 0.9.0
grep -n 'pk_dep(:phoenix_kit' mix.exs       # ">= 3.13.0 and < 4.0.0"
grep -n '"phoenix_kit"\|"leaf"' mix.lock    # 3.13.0 / 0.16.0
grep -n 'unless compilation_or_test_mode?' deps/phoenix_kit/lib/phoenix_kit/cache/cache.ex
mix test                                    # 438 tests, 0 failures
mix precommit                               # all stages green
```
