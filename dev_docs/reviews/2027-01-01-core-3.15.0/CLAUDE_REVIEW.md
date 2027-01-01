# The recently merged PRs on core 3.15.0

- **Reviewer:** Claude
- **Date:** 2027-01-01
- **Scope:** PRs #14, #17, #18, #19 and #20 on core 3.15.0 and Leaf 0.18.3 (from
  core 3.14.1 and Leaf 0.17.2). PR #21 has its own review. Each of these PRs was
  reviewed when it merged; this looks only at what the new core changes for it.

## What changed underneath

Compared `v3.14.1..v3.15.0` in core for every file this module calls. Unchanged:
`CSP`, `Actor`, `PageHeading`, `ModuleRegistry`, `ModuleDiscovery`, `Tab`,
`Permissions`, `Roles`, `Scope`, `Settings`, `RepoHelper`, `PubSubHelper`,
`SchemaPrefix`, `Slug`, `Routes`, and the form, modal, icon and markdown
components. `Checkbox` changed in documentation only. `Activity.log/3` can now
answer `{:error, :rollback}`; the context ignores its result, so nothing breaks.

- **#14** (`dashboards.manage`), **#19** (edit page heading): nothing to change.
- **#17** (`db_connection >= 2.10.3`): the floor is still needed.
- **#18** (Leaf nonces): both nonces still reach Leaf 0.18.3's tags.

## Findings

### BUG - MEDIUM: one widget's text could be saved into another (fixed)

The settings form's editor has an id made from the field (`pk-dash-set-body`),
not from the widget. When a second gear is clicked before the first form appears
(a slow connection), the form changes to the second widget but the browser's
editor keeps the first one's text, and the next keystroke sends it back as the
second widget's. Leaf 0.18.3 has `document_key` for this; the form passes the
widget's id.

### BUG - MEDIUM: the last words typed could be lost on Save (fixed)

Leaf sends the pending text as Save takes its focus, and its component forwards
it to the page as a message. On a busy page (widget refreshes run in the same
process) Save can already be queued ahead of that message, and the text then
arrived after the form had closed. Saving now takes in what has been reported
first. Not seen in practice; found by reading the order of the messages.

### BUG - MEDIUM: a test failed in the first three minutes of every hour (fixed)

PR #20's test of a shifted snapshot subtracted 180 **seconds** for UTC-3. It
passed the rest of the time only because that hour is also in the UTC `datetime`
attribute, so it never checked the shift. It failed once here, at 00:02. It now
reads the painted hour and compares it with three hours earlier.

### IMPROVEMENT - MEDIUM: dates were painted in English first (fixed)

`live_time/1`'s first paint used English day and month names on Estonian and
Russian pages until the browser replaced them, and for good without JavaScript.
Core 3.15.0's `PhoenixKit.Utils.Date.strftime/3` writes them in the page's
language. Word order and capitals can still differ a little from the browser's.

### IMPROVEMENT - MEDIUM: `mix precommit` failed on main (fixed)

`07b4d68` moved bcrypt to 4.0 and left `comeonin` unused in `mix.lock`. Removed.

### NITPICK: the schema manifest carried a copy of core's helpers (fixed)

Regenerated with core 3.15.0's generator, which calls core's instead. The objects
are identical. The hash differs because it now covers each object in full. Credo's
alias check skips this generated file.

## Left as is

- `PhoenixKitDashboards.Format` and `Charts` overlap core's `Utils.Number` and
  `<.bar_chart>`. They hold the widgets' own rules (compact money, figures that
  fit a small box), and nothing is wrong with them.
- PR #20's open points (a view chosen on iPad or Phone, no drop below row 160)
  are the author's decisions; core does not change them.

## Verification

- `mix test` on PostgreSQL: 1 doctest, 549 tests, 0 failures. Run in four
  partitions, each with a database of its own.
- `test/js`: all five suites pass.
- `mix precommit`: clean.
- The tests for the two form fixes and the dates fail with the fixes taken out.
- Not checked in a browser.
