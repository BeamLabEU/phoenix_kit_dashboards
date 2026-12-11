# PR #19 — Name the dashboard edit page by its record

- **Author:** mdon
- **State:** OPEN, reviewed at `e08e6e0` (2026-12-11)
- **Reviewer:** Claude
- **Files:** `web/dashboard_form_live.ex`, `test/web/dashboards_live_test.exs`,
  the four gettext catalogues.

**Verdict: good to merge.** No bugs. One gap that closes by itself when core
releases `page_heading`; nothing to fix on main first.

## Summary

The edit form drops the record crumb and sets `page_title` to "Edit <name>",
`page_heading` to the name and `page_heading_path` to the builder. Core's
header (BeamLabEU/phoenix_kit#1105) shows the heading, linked, in place of the
title; the browser tab keeps the title.

## Checked

- **Merged with main (`3c03a78`): no conflicts, full suite passes against
  PostgreSQL** — 438 tests, 0 failures, the PR's new test and the three CSP
  suites included. `mix precommit` on the merge is clean (compile
  `--warnings-as-errors`, unused-lock check, `hex.audit`, format, credo
  `--strict`, dialyzer).
- **The assigns match core's contract.** In core's main, `admin.html.heex`
  passes `assigns[:page_heading]` and `assigns[:page_heading_path]` to the
  layout, and core's admin `on_mount` clears both on every `handle_params`
  after the first. The form sets them in `handle_params`, which is where core
  says to, so they survive.
- **An older core ignores them.** The 3.11.0 layout reads its assigns by name
  (`assigns[:page_title]` …), so two unknown assigns change nothing and the
  header shows `page_title`.
- **The catalogues.** One new msgid, `Edit %{name}`; every other changed line is
  a source reference. `et` ("Muuda %{name}") and `ru` ("Изменить %{name}") are
  the same strings core uses for its own msgid. `Edit` is still used by the
  library's row action, so nothing went obsolete. `mix gettext.extract --merge`
  on the merge leaves the catalogues unchanged.
- **The blank-name branch cannot be reached today**: the changeset requires a
  title and the form defaults a blank one. It reuses the existing
  "Untitled Dashboard" msgid (the PR text says "Untitled"), which is the better
  choice here.

## Findings

- **IMPROVEMENT - MEDIUM (open; closes with the core release).** On every
  released core the edit page loses its link to the builder. `page_heading` is
  in core's main but not in 3.11.0 (locked) or 3.10.0 (the floor). Before, the
  header read `Dashboards / Ops board / Edit` with the name linking to the
  builder. After, on a released core, it reads `Dashboards / Edit Ops board`
  with no link, and the form itself only links back to the library. The PR text
  covers the title fallback but not the link. It is also a temporary exception
  to "every name is a link" in AGENTS.md. Posts, Projects and Newsletters
  shipped the same way, so I left it: keeping the crumb on old cores would need
  feature detection this module just removed for CSP (`c4c58d6`). If the gap
  matters, merge after core's release rather than add a fallback.
- **NITPICK (open, for when the floor reaches that core release).**
  `assign_edit_titles/2` repeats core's `PhoenixKitWeb.PageHeading.assign_edit/3`
  by hand, because that module is not in a released core. Two differences to
  settle when switching to it: core trims the name and this copy does not, and
  core's blank name is "Untitled", not "Untitled Dashboard".
- **NITPICK (not fixed).** The new test reads the assigns out of the process
  (`:sys.get_state(view.pid).socket.assigns`), the only test here that does.
  The test layout renders no admin header and the installed core has no
  `page_heading`, so there is nothing rendered to assert on yet. Worth
  replacing with a rendered assertion once the floor carries the header.
- **NITPICK (not fixed).** `page_crumbs` is now `[]` in `mount/3` and again in
  both `handle_params/3` branches; the two in `handle_params/3` are redundant.
