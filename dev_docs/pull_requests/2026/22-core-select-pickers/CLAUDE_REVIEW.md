# PR #22: Use core's select for the layout, preview and placement pickers

- **Author:** mdon
- **Reviewer:** Claude
- **Date:** 2027-01-01
- **Reviewed at:** `fc98f18`, merged onto `main` at `10fba79` (0.11.0), against core 3.15.0 from Hex

**Verdict: merged, with the fixes below in the next commit.** The swap is right
and `layout_options/1` removes a real duplicate. The Places form lost its label
association on the way, and had an older bug of its own.

## Checked

- The core floor is already `>= 3.15.0` (`1747099`), and `<.select>` passes
  `aria-label` through to the `<select>`.
- Option order, values and the selected one are the same as before in all five
  pickers. `options_for_select/2` compares as strings, so a subject id that is
  not a string now matches too.
- No new msgids: the joined "Dashboard (shared only)" uses the two that existed.

## Findings

### BUG - MEDIUM: the "Show it here" labels named nothing (fixed)

The old markup put each `<select>` inside its `<label>`. Core's label stands
beside the select and points at it with `for={@id}`; no `id` was passed, so there
was no `for`. Clicking a label did nothing and a screen reader read the select
without a name. Each field now has an id made from the place and the field.

### BUG - MEDIUM: changing the audience cleared the chosen dashboard (fixed, older than the PR)

The page kept only the audience. LiveView resets a select to the option the
server marked `selected` whenever it patches the form, so picking a dashboard and
then "A role" emptied the dashboard again, and so did any refusal ("Pick a
role."). Reproduced with LiveView's own bundled morph code in jsdom. The page now
keeps every field of the form, clears them after a dashboard is placed, and
starts afresh when the form is opened.

### IMPROVEMENT - MEDIUM: nothing tested the swapped pickers but one (fixed)

Only the project tab's layout picker had tests. `places_live_test.exs` and
`picker_components_test.exs` cover the Places form, the slot header's picker, the
preview bar and `layout_options/1`.

### NITPICK: Priority kept the old label style between two core fields (fixed)

It is core's `<.input>` now, so the row has one label style.

### NITPICK: the preview picker had no name, and two forms had no id (fixed)

"Preview as" stands outside the form, so its select carries an `aria-label`. The
Places and preview forms have ids, which LiveView asks for to recover a form.

## Verification

- `mix test` on PostgreSQL: 1 doctest, 557 tests, 0 failures. `test/js`: all five
  suites pass. `mix precommit`: clean.
- Five of the eight new tests fail on the PR's own code.
- Not checked in a browser: the widths and spacing of the swapped selects are
  read from the markup only.
