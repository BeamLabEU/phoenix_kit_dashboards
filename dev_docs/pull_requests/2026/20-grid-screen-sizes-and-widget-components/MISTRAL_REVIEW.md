# PR #20 — recheck after the merge (grid, screen sizes, widget components, charts, clocks)

- **Author:** mdon
- **State:** merged as `5ff30aa` (2026-12-23) together with the review fixes `027e2fd`
- **Reviewer:** Mistral Vibe, 2026-12-23 — recheck of `CLAUDE_REVIEW.md` against main @ `5ff30aa` (`a927f76` adds one comment fix from this recheck)
- **Prior review:** Claude (bugs found, fixed in `027e2fd` before the merge)

**Verdict: the merge is sound.** All seven bugs Claude found are fixed on main and
each fix was confirmed in the code, not just in the commit message. No new bugs
found. One stale comment fixed by this recheck (`a927f76`). Claude's open items
are either still open by design or now documented as deliberate — see below.

## Verified fixed on main

1. **Reset from iPad on Computer destroyed the arrangement** — `reset_layout/2`
   (`dashboards.ex`) materializes the source as shown before dropping the size's
   own entries. `materialize_grid/2` is idempotent (`grid_materialized?/2`), so
   pinning unconditionally is safe.
2. **Deleting Computer had the same effect** — `delete_layout/2` pins the first
   remaining size when it followed the deleted one
   (`Layouts.source_id(dashboard, lead) == id` → `materialize_grid`).
3. **A board past 160 rows was shuffled** — `Grid.split_pinned/3` orders `rest`
   by the rows as GIVEN (before `normalize/2` caps them); the JS `gridPrep`
   mirrors it (`rows[a.i] - rows[b.i] || byCell(a, b)`), and the shared cases in
   `test/js/settle_cases.json` cover it.
4. **Settings below the size's rows could not be saved** — the Row input's max
   is now `max(Grid.max_rows(), @grid_y)` (`builder_components.ex`), the grid's
   own cap rather than the size's rows.
5. **`Charts.line/1` drew outside the plot** — `geometry/5` takes `marks` so an
   automatic scale covers the target, and `y_of/3` clamps to 0..100 so nothing
   (target, area, zero line) draws outside the plot.
6. **A widget added on one size took a scaled default span elsewhere** —
   `derive_from` scales only when the source stores its own span for the widget
   (`own_span?/2`); otherwise the type's default is kept.
7. **`kept_settings/1` posted `"false"` for unset hidden fields** — `kept_value/2`
   is type-aware: an unset boolean posts `"false"`, any other unset field posts
   `""` — the same thing a cleared visible input posts.

## Claude's open findings — status on main

- **IMPROVEMENT - MEDIUM (view chosen on iPad/Phone never shown on the auto
  board): still open, the author's call.** `Layouts.render_layout_id/2`'s
  moduledoc documents the behaviour; the builder still offers the view choice on
  every size without a hint. Left open.
- **NITPICK (`DashboardFitScreen` / `fit_screen` leftovers): present but
  deliberate.** `dev_docs/guides/2026-09-08-layout-model.md` documents both
  `DashboardGridFit` and `DashboardFitScreen` as "kept by name only". The
  `set_grid_dims/4` doc still names the "Fit this screen" button; the
  `fit_screen` event still exists and calls it, so the mention is defensible
  while the event is kept. Downgraded to documented behaviour.
- **NITPICK (no drop below row 160): still open, a design limitation.** Server
  (`add_widget_at` clamps `y` to `Grid.max_rows() - h`) and JS (`gridPrep` caps
  at `MAX_ROWS`) agree. Left open.
- **NITPICK (stale `settle` comment in the bundle): FIXED by this recheck** —
  `a927f76`. The block above `MAX_ROWS` still described push-and-compact
  ("takes the highest free row … then everything floats as high as it can");
  rewritten as an accurate header for the shared lattice helpers.

## Rechecked and found sound (beyond Claude's list)

- **`@write_events` vs every `do_handle_event/3` clause:** all write events are
  listed, including this PR's three new ones (`tidy_layout`, `reset_layout`,
  `set_screen`). Each unlisted clause was read and confirmed session-local
  (`set_layout`, `cancel_rename_layout`, `toggle_grid_lines`, `close_settings`,
  `preview_as`); `refresh_pause`/`refresh_resume` bypass the dispatcher but touch
  only the process dictionary. The list is still kept by hand and fails open.
- **One write choke point:** every layout mutation reaches the DB through
  `persist/1` (the `rev` compare-and-swap `update_all`); only `create`
  (insert) and `delete` bypass it, legitimately.
- **CSP:** every inline `<style>`/`<script>` in `lib/` carries the module's
  nonce; both embedded views keep `on_mount PhoenixKitDashboards.Web.CSP`.
- **Gettext:** `Widgets.__catalog_strings__/0` anchors the new widgets' catalog
  strings (World clock, Countdown, Module stats and their settings labels);
  `translatable_labels/0` pins the new "Widget kit" tab label; et and ru are
  fully translated, en deliberately falls back to the msgid.
- **Kit page:** checks `can_manage_shared?/1` at mount; its static route
  precedes `dashboards/:uuid`.

## Verification

- `mix test`: 1 doctest, 534 tests, 0 failures (PostgreSQL).
- `node test/js/*.test.cjs`: 43 pass, 0 fail across the five suites — run before
  and after `a927f76`.
- `mix precommit` (compile `--warnings-as-errors`, format, credo `--strict`,
  dialyzer): clean.
- Not checked in a browser.
