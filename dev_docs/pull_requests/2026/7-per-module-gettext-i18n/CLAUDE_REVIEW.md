# Claude Review — PR #7 (per-module Gettext i18n)

Reviewed 2026-08-12 as part of the ecosystem PR sweep, together with PR #8
(`../8-shared-test-db-env/CLAUDE_REVIEW_2026-08-12.md`). The sweep's summary,
including a pre-existing slug-test repair unrelated to either PR, is in
`dev_docs/reviews/2026-08-12-pr-sweep/CLAUDE_REVIEW.md`.

**Verdict: APPROVED**, with one gate failure introduced by #7 that had to be
fixed before release.

## Review

**The backend switch is complete.** Audited every file in `lib/` containing a
`gettext`/`ngettext`/`gettext_noop` call — 10 files, all 10 carrying `use
Gettext, backend: PhoenixKitDashboards.Gettext`. None left on core's backend,
including the two LiveComponents and `Web.ProjectDashboardLive`, which uses
plain `Phoenix.LiveView` rather than `use PhoenixKitWeb` and so had an explicit
core-backend `use` line to replace.

**The catalogues are mechanically sound.** Parsed all three `.po` files:

| Check | en | et | ru |
|---|---|---|---|
| Entries | 125 | 125 | 125 |
| `fuzzy`-flagged | 0 | 0 | 0 |
| Empty `msgstr` | 0 | 0 | 0 |
| `%{...}` placeholder mismatch | 0 | 0 | 0 |

Plural handling is right: one plural msgid per locale, with a full `msgstr[2]`
in ru and none in en/et.

**`translate_catalog/1`'s rerouting is the subtle part, and it's correct.** It
now looks widget catalog data up in this module's backend instead of core's.
That would silently regress every built-in widget's name and description to raw
English if those strings weren't in the new catalogues — but
`Widgets.__catalog_strings__/0` already pins them with `gettext_noop/1`, and
widgets.ex now uses this backend, so the anchor lands in the right `.pot`.
Spot-checked the resulting translations rather than trusting the mechanism:
`Note` → `Заметка`, `Clock` → `Часы`, `Digital` → `Цифровой`, `Analog` →
`Аналоговый`, `Timezone` → `Часовой пояс`. All present.

The `translatable_labels/0` anchor is right for the same reason it was in
`phoenix_kit_ai` #17: `admin_tabs/0` declares labels as plain struct literals
that `mix gettext.extract` cannot see, and `mix gettext.merge` deletes any
`.po` entry absent from a freshly built `.pot`. The PR's own note is accurate —
`"Dashboards"` would survive today only by coincidence, because a literal
`gettext("Dashboards")` happens to exist in `DashboardsLive`'s page title,
while the other three labels have no such accident to protect them.

No red flags against the Phoenix skill's checklist: no queries added to
`mount/3`, no PubSub topics touched, no `terminate/2` or `start_async` usage.

## Fixed on `main`: PR #7 left the gate red

`mix precommit` failed at dialyzer after the merge. Gettext 1.0 + Expo 1.1
generate a `Gettext.Plural.plural/2` call against Expo's **opaque**
`PluralForms` struct inside the code `use Gettext.Backend` writes, which
Dialyzer reports as `call_without_opaque` at `gettext.ex:1` — three warnings,
one per locale's plural form.

This is a known upstream false positive in code nobody here authors, and every
sibling package that owns a Gettext backend already carries the same skip
(`phoenix_kit_ai`, `phoenix_kit_crm`, `phoenix_kit_manufacturing`,
`phoenix_kit_warehouse`). PR #7 added the backend without it.

Fixed by adding `.dialyzer_ignore.exs` scoped to that one file and that one
warning type — so real opacity violations elsewhere still surface — and wiring
`ignore_warnings: ".dialyzer_ignore.exs"` into `mix.exs`'s dialyzer config, the
same shape `phoenix_kit_ai` uses. Dialyzer now reports `Total errors: 3,
Skipped: 3, Unnecessary Skips: 0`.

