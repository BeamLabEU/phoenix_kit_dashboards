# PR #14 — Add dashboards.manage for shared dashboards and Places

- **Author:** mdon
- **State:** merged as `6883aaf` (2026-10-27); reviewed after the merge, 2026-12-23
- **Reviewer:** Claude. `GROK_REVIEW.md` holds the findings from before the merge.

**Verdict: sound.** No bugs found, nothing changed.

## Checked

- **One rule, used everywhere.** `Helpers.manageable_by?/2` decides for the
  library, the form, the builder and the slot header; `can_manage_places?/1`
  and `can_manage_shared?/1` read the same key. All fail closed without a scope.
- **Every builder write event is in `@write_events`.** Compared the list with
  every `do_handle_event/3` clause: the ones left out (`set_layout`,
  `cancel_rename_layout`, `toggle_grid_lines`, `close_settings`, `preview_as`)
  only change what the session looks at. The list is kept by hand and fails
  open: a new event that writes must be added to it.
- **The form cannot share without the key.** `shares?/1` covers the only two
  `scope` values `scope_attrs/2` turns into a shared or role dashboard; any
  other value becomes personal. An update re-reads the row and checks again.
- **The backfill** sets its flag only after every grant succeeded, and reads
  the grants with a query that raises, so a failed lookup is retried.
- **Places** checks at mount and in each of its three write events.

## Findings

- **NITPICK (not fixed; documented behaviour).** Permission is read from the
  scope assigned at mount, so a revoked key still works in a page already open
  until the scope is refreshed.
