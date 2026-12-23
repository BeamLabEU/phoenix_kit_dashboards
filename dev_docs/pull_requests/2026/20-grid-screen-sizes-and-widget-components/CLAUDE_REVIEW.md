# PR #20 — Rework the grid, add screen sizes, widget components, charts and clocks

- **Author:** mdon
- **State:** OPEN, reviewed at `6570d48` (2026-12-23), merged locally with main (`44bb61c`)
- **Reviewer:** Claude
- **Fixes:** commit `027e2fd` on the branch `pr-20-review-fixes` of this
  repository. Not on main and not in the PR yet.

**Verdict: merge together with the fixes.** The design holds up. One finding
loses a user's arrangement, so the PR should not go in without them.

## Findings

All "fixed" items have a test that failed before the fix.

- **BUG - HIGH (fixed).** "Reset from iPad" on Computer destroys the board's
  arrangement. `reset_layout/2` dropped Computer's cells, but an iPad nobody
  arranged is itself derived from Computer, so nothing was left to derive from:
  every widget fell back to its default size and packing, on every size that
  was not arranged by hand. The source is now pinned as shown first.
- **BUG - MEDIUM (fixed).** Deleting Computer had the same effect on the
  remaining sizes. The size that becomes first is now pinned as shown.
- **BUG - MEDIUM (fixed).** A board longer than 160 rows is shuffled.
  `Grid.settle/3` capped each widget's row and then sorted by the capped rows,
  so widgets past the cap were ordered by height and id. A phone board reaches
  that with about 12 full-width widgets of 14 rows. They now settle in the
  order of the rows as given; the JS `settle` / `packUp` do the same, and
  two shared cases cover it.
- **BUG - MEDIUM (fixed).** The settings of a widget lying below the size's
  rows cannot be saved. The Row input had `max` = the size's rows, but the
  board now grows past them, so the browser refuses the whole form. Common on
  Phone (25 rows). The maximum is now the grid's own cap.
- **BUG - MEDIUM (fixed).** `Charts.line/1` drew a `target` above the data
  outside the plot (the automatic scale ignored it), and a `min` above zero
  filled the area below the plot, over the axis labels. The scale now covers
  the target, and positions are clamped to the plot. A negative target was
  drawn at zero; it is now drawn where it is.
- **BUG - MEDIUM (fixed).** A widget added on Phone or iPad got a scaled
  default size elsewhere: a 16-column note became 32 columns on Computer. A
  widget its source has no span for now takes the type's default.
- **BUG - MEDIUM (fixed).** `kept_settings/1` posted `"false"` for any unset
  field hidden by `views`, so an unset text or number setting was saved as the
  text "false". Only provider widgets could hit it; the built-in one is boolean.
- **IMPROVEMENT - MEDIUM (open, the author's call).** A view chosen on the iPad
  or Phone tab is never shown to a viewer on "Fits the screen": that board
  draws each widget once, with Computer's view. The moduledoc of
  `Layouts.render_layout_id/2` says so, but the builder offers the choice on
  every size without a hint.
- **NITPICK (open).** The "Fit this screen" button is gone, but its
  `DashboardFitScreen` hook, the `fit_screen` event and the mention in
  `set_grid_dims/4`'s doc remain.
- **NITPICK (open).** A widget cannot be dropped below row 160, even on a board
  that already reaches further. Preview and server agree.
- **NITPICK (open).** The hook bundle's comment on `settle` still describes the
  old push-and-compact ("takes the highest free row"); the code is free placement.

## Checked and found sound

- The three new write events (`tidy_layout`, `reset_layout`, `set_screen`)
  are in `@write_events`; the kit page checks `dashboards.manage` at mount and
  its static route precedes `dashboards/:uuid`.
- Every new inline `<style>` / `<script>` carries the nonce. The generated CSS
  holds only normalized integers and fixed ids.
- Boards from before sizes are adopted on read; every write of the list goes
  through `Layouts.put_layouts/2`, and all writes still go through `persist/1`.
- Wall times agree between server and browser at both daylight-saving changes.
- No missing or fuzzy translations in en, et or ru.

## Verification

On the merge with the fixes: 1 doctest and 534 tests, 0 failures, against
PostgreSQL; the five JavaScript suites pass; compile `--warnings-as-errors`,
unused-lock check, `hex.audit`, format, credo `--strict` and dialyzer clean.
Not checked in a browser.
