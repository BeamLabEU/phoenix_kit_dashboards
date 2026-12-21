# Release report: 0.10.0 (Claude)

This report covers `git diff 0.9.0..<release commit>`: everything since the
0.9.0 tag, plus the release commit. It is written so that another agent can
recheck the work. Each claim names the command or file that backs it.

## What is in the release

| Change | Where | Origin |
|---|---|---|
| Edit page names its dashboard: tab "Edit <name>", header shows the name linking to the builder, record crumb dropped | `web/dashboard_form_live.ex` | PR #19 (`60bc51d`), finished in the release commit |
| Core floor `>= 3.10.0` → `>= 3.13.0` | `mix.exs`, `test/core_pin_conformance_test.exs` | release commit |
| The form calls core's `PhoenixKitWeb.PageHeading.assign_edit/3` instead of a hand copy, and the redundant `page_crumbs` assigns are gone | `web/dashboard_form_live.ex` | release commit (PR #19 follow-ups) |
| Dead Leaf `style_nonce` feature check removed from the test; Leaf/floor docs updated | `test/web/builder_live_csp_test.exs`, `web/csp.ex`, `web/builder_components.ex`, `AGENTS.md` | release commit |
| `Edit %{name}` msgid dropped (core translates it); source-reference churn | `priv/gettext/*` | `mix gettext.extract --merge` |
| Lock upgrades (core 3.10.0 → 3.13.0, Leaf 0.13.10 → 0.16.0, LiveView 1.2.15 → 1.2.18, Phoenix 1.8.17 → 1.8.19, Ueberauth family to 0.12/0.14/0.9/0.11, others patch-level) | `mix.lock` | `3c03a78`, `db3f282` |
| Version 0.10.0, CHANGELOG entry, README install snippet `~> 0.10` | `mix.exs`, `CHANGELOG.md`, `README.md` | release commit |
| Review docs for PRs #17–#19; #19 follow-up updated | `dev_docs/pull_requests/2026/1{7,8,9}-*` | `b0a6492`, `f1f606a`, release commit |

**Why a minor bump (0.10.0), not a patch:** the new floor stops hosts on core
3.10–3.12 from resolving this release. The 0.9.0 release set the same
precedent.

## Why 3.13.0 is the right floor

- `PhoenixKitWeb.PageHeading` (`assign_edit/3`, `display_name/1`) and the
  admin header's `page_heading` / `page_heading_path` rendering first appear in
  core 3.12.0 (core CHANGELOG 3.12.0, "Edit pages show the record name in the
  header"). The form now calls `PageHeading` directly, so on a core older than
  3.12 the edit page would crash at runtime. Compilation only warns about the
  missing module (an error under `--warnings-as-errors`).
- The user asked for 3.13.0. It is also the only core this release is tested
  against: the lock holds exactly `phoenix_kit 3.13.0`, so floor = tested.
- Core 3.13.0 requires `leaf ~> 0.15` (`deps/phoenix_kit/mix.exs`), so Leaf's
  `style_nonce` (added in Leaf 0.13.5) is always there. That made the
  `@leaf_style_nonce?` skip guard in `builder_live_csp_test.exs` dead code, and
  a dead skip could hide a regression, so I removed it.
- The ceiling stays open (`< 4.0.0`). `core_pin_conformance_test.exs` now has
  `@floor "3.13.0"` and must reject 3.10.0, 3.11.0, 3.12.0 and 3.12.9.

## Review of everything since 0.9.0

### Fixed in the release commit

1. **IMPROVEMENT - MEDIUM: header link to the builder (PR #19 follow-up).**
   On cores before 3.12 the edit page lost its link back to the builder. The
   new floor makes every supported core render `page_heading_path`, so this is
   closed.
2. **NITPICK: hand copy of core's `PageHeading.assign_edit/3`.** It is replaced
   by the core call. This changes one behaviour on purpose: a blank title now
   reads "Untitled" (core's msgid) instead of "Untitled Dashboard". A blank
   title cannot reach this page, because the changeset requires a title and
   the form defaults a blank one. Titles are now trimmed.
3. **NITPICK: redundant `page_crumbs: []`** in both `handle_params/3`
   branches. Removed; the assign in `mount/3` remains.
4. **NITPICK: stale floor and Leaf rationale** in `mix.exs`, `web/csp.ex`, a
   HEEx comment in `builder_components.ex`, `AGENTS.md` (Depends on, CSP
   section) and the pin test's moduledoc. All now cite 3.13.0 and Leaf 0.15.
   The `<.live_component module={Leaf}>` form stays: the CSP source test and
   the settings-id contract are written against it. Its old justification (an
   older Leaf warning through `<.leaf_editor>`) no longer applies.

### Checked and found sound

- **Translations of the core msgids.** `PageHeading` translates through
  `PhoenixKitWeb.Gettext`. Core's `phoenix_kit_web/users/auth.ex` (around lines 1670–1677) sets that
  backend's locale and the global one, so the module's backend and core's agree on an admin page. Core's `ru`
  catalogue has `Edit %{name}` → "Изменить %{name}", the same string this
  module carried, and `Untitled` → "Без названия".
- **Core clears `page_heading` on patch.** Core's admin `on_mount` clears
  `page_heading` on every `handle_params` after the first. The form assigns it
  in `handle_params/3`, so it survives.
- **Leaf 0.15/0.16 behaviour change.** Leaf now shows the HTML tab only for
  `html_mode={true}` or `mode={:html}`
  (`deps/leaf/lib/leaf.ex` `effective_deny`). The Note editor passes
  `mode={editor_mode()}`, so a site whose editor mode is HTML still gets it,
  and every other site loses the tab. That arrives with core and Leaf, not
  with this package; the CHANGELOG mentions it so hosts are not surprised.
  `normalize_mode/1` still covers every value of Leaf's `mode` attribute
  (`:visual | :hybrid | :markdown | :html`).
- **Sidebar highlighting under core 3.13** ("a hidden admin page lights its
  parent tab, and only one"). The hidden `dashboards/new`, `/:uuid/edit` and
  `/:uuid` tabs have `parent: :admin_dashboards`, the same tab the
  top-level regex match already lights, so nothing lights twice.
  **Reasoned from the sources only; not checked in a running host.**
- **No other core 3.11–3.13 change touches this module.** I read the core
  CHANGELOG for 3.11.0–3.13.0. The breaking items are Ueberauth 0.12, the
  Etcher 0.33 requirement, V239–V241 migrations, Settings → API wording and the
  Modules page tabs. This module uses none of them.

### Still open (not release blockers)

- **NITPICK (PR #19): the edit-page test reads assigns out of the process**
  (`:sys.get_state`). `test/support/test_layouts.ex` renders no admin header,
  so there is no rendered header to assert on. Closing it needs a harness
  that renders core's `LayoutWrapper.app_layout/1`.
- **Test-log noise:** repeated `Cache settings unavailable … unknown
  registry: PhoenixKit.Cache.Registry` warnings. They come from core's
  `PhoenixKit.Cache`, which logs and degrades gracefully when its registry is
  not started, and the test helper does not start it. No test fails because
  of them. I did not check whether they were also present under core 3.10.

## Verification

The full suite and `mix precommit` ran just before the version, CHANGELOG and
README edits. After those edits I reran only 61 targeted tests and the format
check. `VIBE_REVIEW.md` reran the full suite and the gate on the committed tree.

| Check | Result |
|---|---|
| `mix deps.get` | resolves; lock unchanged by the floor raise (already 3.13.0) |
| `mix gettext.extract --merge` | 1 removed (`Edit %{name}`) per locale, 0 new, 0 fuzzy |
| `mix test` (PostgreSQL available, integration included) | **438 tests, 0 failures, 0 skipped** |
| `mix precommit` (`compile --force --warnings-as-errors`, `deps.unlock --check-unused`, `hex.audit`, `format --check-formatted`, `credo --strict`, `dialyzer`) | passed; dialyzer "Skipped: 3, Unnecessary Skips: 0" = the documented Gettext ignores |

**Not done, and left to the maintainer:** push, `mix hex.publish`, tag `0.10.0`
(bare-number tag form, as `git tag --sort=-creatordate | head -1` shows `0.9.0`),
`gh release`. Tag only after the push has landed and the publish has succeeded.

## How to recheck

```bash
git show --stat HEAD                                     # the release commit
git diff 0.9.0..HEAD -- lib test mix.exs                 # all code changes since 0.9.0
grep -n 'pk_dep(:phoenix_kit' mix.exs                    # ">= 3.13.0 and < 4.0.0"
grep -n '"phoenix_kit"\|"leaf"' mix.lock                 # 3.13.0 / 0.16.0
grep -n 'leaf' deps/phoenix_kit/mix.exs                  # core's `~> 0.15`
sed -n 1,60p deps/phoenix_kit/lib/phoenix_kit_web/page_heading.ex
mix test && mix precommit
```

Useful counter-checks:

- **The floor is not too low.** Point `PHOENIX_KIT_PATH` at a 3.11.x checkout
  in a scratch copy. `mix compile --warnings-as-errors` should fail on
  `PhoenixKitWeb.PageHeading`; a plain compile only warns. (I did not run this.)
- **No feature detection for core APIs is left behind.** Run
  `grep -rn "ensure_loaded\|function_exported" lib`. Every hit should probe a
  duck-typed provider or widget module, or core's `Migrations.Helpers` (on
  purpose, see `migrations.ex:400`), never a core API that the floor already
  guarantees.
