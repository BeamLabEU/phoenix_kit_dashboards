# PR #14 — recheck on current main (dashboards.manage for shared dashboards and Places)

- **Author:** mdon
- **State:** merged as `6883aaf` (2026-10-27); rechecked against main @ `5ff30aa`, after PR #20 landed
- **Reviewer:** Mistral Vibe, 2026-12-23
- **Prior reviews:** Grok (before the merge), Claude (after the merge, 2026-12-23 — sound)

**Verdict: still sound.** Every claim in Claude's post-merge review holds on
current main; the permission model survived PR #20's large builder rework
unchanged. No new findings.

## Rechecked on current main

- **One rule, used everywhere.** `Helpers.manageable_by?/2` (personal → owner
  only; anything else → `can_manage_shared?/1`), and `can_manage_places?/1`
  delegates to the same `dashboards.manage` key. All fail closed on a nil
  scope. Used by the library, the form, the builder (`can_manage?/2`), the slot
  chrome, Places, and the kit page PR #20 added.
- **Every builder write event is in `@write_events`.** Compared the list with
  every `do_handle_event/3` clause on current main: all write events are
  listed, including PR #20's three new ones (`tidy_layout`, `reset_layout`,
  `set_screen`). Each unlisted clause was read and confirmed session-local
  (`set_layout`, `cancel_rename_layout`, `toggle_grid_lines`, `close_settings`,
  `preview_as`); `refresh_pause`/`refresh_resume` bypass the dispatcher but set
  only process-dictionary flags. The list is still kept by hand and fails open:
  a new event that writes must be added to it.
- **The form cannot share without the key.** `shares?/1` is a superset of what
  `scope_attrs/2` can escalate (`system`, `role`); a bogus or blank role uuid
  degrades to personal, never to an unchecked role. The update path re-fetches
  the row and re-checks `editable_by?/2` (viewable AND manageable), so a
  re-scope while the form sat open fails closed in both directions.
- **The backfill** sets its flag only when every grant succeeded and the
  setting write landed, and reads the grants with a query that raises, so a
  failed lookup is retried on the next boot.
- **Places** checks at mount and wraps each of its three write events
  (`place`, `unplace`, `set_priority`) in `authorized/2`, which re-reads the
  scope as it is now.
- **Personal fork/reset** (`Web.Personal`, shared by SlotLive and
  AdminHomeLive): fork clones the on-screen board for the actor and places the
  copy; reset pattern-matches `scope: "personal"` with `owner_user_uuid` == the
  actor, so it cannot unplace anyone else's copy.

## Findings

- **None new.** Claude's nitpick — permission is read from the scope assigned
  at mount, so a revoked key still works in a page already open until the scope
  is refreshed — is still accurate and remains documented behaviour.

## Verification

- `mix test`: 1 doctest, 534 tests, 0 failures (PostgreSQL).
- `mix precommit` (compile `--warnings-as-errors`, format, credo `--strict`,
  dialyzer): clean.
