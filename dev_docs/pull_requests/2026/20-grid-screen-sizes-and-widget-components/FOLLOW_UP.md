# PR #20 — follow-up

How each finding from `CLAUDE_REVIEW.md` was resolved. Fixes are in `027e2fd`,
merged in `5ff30aa`; rechecked on main by Mistral Vibe 2026-12-23 (see
`MISTRAL_REVIEW.md`).

- **BUG - HIGH** — Reset from iPad on Computer destroyed the arrangement:
  FIXED `027e2fd` (the source is pinned as shown first).
- **BUG - MEDIUM** — Deleting Computer had the same effect: FIXED `027e2fd`
  (the size that becomes first is pinned as shown).
- **BUG - MEDIUM** — A board past 160 rows was shuffled: FIXED `027e2fd`
  (settle orders by the rows as given; the JS preview mirrors it; shared
  cases added).
- **BUG - MEDIUM** — Settings of a widget below the size's rows could not be
  saved: FIXED `027e2fd` (the Row input's max is the grid's own cap).
- **BUG - MEDIUM** — `Charts.line/1` drew the target / the area outside the
  plot: FIXED `027e2fd` (the scale covers the target; positions clamped).
- **BUG - MEDIUM** — A widget added on one size took a scaled default span
  elsewhere: FIXED `027e2fd` (the type's default when the source has no span).
- **BUG - MEDIUM** — `kept_settings/1` posted `"false"` for unset hidden
  fields: FIXED `027e2fd` (type-aware `kept_value/2`).
- **IMPROVEMENT - MEDIUM** — A view chosen on iPad/Phone is never shown on the
  auto board: OPEN, the author's call (documented in `render_layout_id/2`'s
  moduledoc; no builder hint).
- **NITPICK** — `DashboardFitScreen` / `fit_screen` leftovers: documented as
  deliberate in `dev_docs/guides/2026-09-08-layout-model.md` ("kept by name
  only"); left as is.
- **NITPICK** — No drop below row 160: OPEN, design limitation (server and JS
  agree).
- **NITPICK** — Stale `settle` comment in the bundle: FIXED by Mistral Vibe in
  `a927f76` (rewritten as an accurate header for the shared helpers).
