# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## 0.11.0 - 2027-01-01

No database migration. Existing boards keep their arrangement: a board's first layout becomes its Computer size, and nothing is rewritten until the board is next edited.

### Added

- **Screen sizes** (#20). Every grid board has Computer, iPad and Phone arrangements (64, 32 and 16 columns), plus custom ones such as a wall TV. A viewer gets the one that fits the board's width, chosen in CSS alone. A size nobody has arranged is derived from Computer, and **Reset from …** derives it again.
- **World clock and Countdown widgets** (#20). World clock shows up to six places, each with its day and how far ahead or behind it is. Countdown runs to a moment, then shows the time since or a message.
- **Parts to build widgets from** (#20): `PhoenixKitDashboards.Components` (the card with its empty, loading, denied and error states, live times and an analog dial), `Charts` (figures, progress, bars, columns, lines, record lists) and `Format` (numbers, money and short forms in English, Estonian and Russian). They size themselves to their box, use the theme's colours and work under a nonce-only Content-Security-Policy.
- **A widget kit page** at `dashboards/kit`, for holders of `dashboards.manage`, shows every component and built-in widget at each box size, light and dark.
- **Two additions to the widget contract:** a settings field may be `type: :datetime`, and `views: ["analog"]` shows a field only while one of those views is chosen.

### Changed

- **Requires `phoenix_kit >= 3.15.0 and < 4.0.0`** (was `>= 3.13.0`). A host on an older core updates core together with this release (`mix deps.update phoenix_kit`).
- **A grid board fills the page's width with real 25px rows** (#20), grown up to 45px on a tall window, instead of scaling a fixed picture to fit. The page scrolls and lists show whole rows.
- **A widget stays where it is dropped** (#20). What it lands on moves down instead of the drop being refused, nothing moves up, and **Tidy up** closes the gaps. The whole card is the drag handle, and the other widgets move live while dragging.
- **The Clock is rebuilt** (#20). A new one shows the viewer's own time; cities follow daylight saving, and the date, seconds and timezone appear as the box allows. The browser keeps the time, so the server no longer re-renders it every second. A saved timezone is kept, fixed offsets included.
- **A placed board's actions** (Make it mine, Change, Edit layout) are in a ⋮ menu, and its header is slimmer (#20).
- **The dashboard form page** uses the same width as the other admin pages and no longer repeats its title; the admin header has it.
- **The layout, preview and placement pickers** use core's select (#22).

### Fixed

- **`mix phoenix_kit.update` no longer takes an unreadable database for a missing installation** (#21). The migration version is read through core's `PhoenixKit.Migrations.ModuleChain`, which raises when it cannot read instead of answering 0.
- **One widget's rich text could be saved into another** when a second widget's settings were opened before the first form had appeared.
- **The last words typed into a rich-text setting could be lost on Save** while the page was busy refreshing widgets.
- **The placement form on Places keeps the dashboard already chosen** when the audience is switched or the save is refused (#22).

## 0.10.0 - 2026-12-20

### Changed

- **Requires `phoenix_kit >= 3.13.0 and < 4.0.0`** (was `>= 3.10.0`). A host on core 3.10–3.12 updates core together with this release (`mix deps.update phoenix_kit`). The edit form now calls core's `PhoenixKitWeb.PageHeading`, and core's `leaf ~> 0.15` means the rich-text editor always honours the `style_nonce` it is given.
- **The dashboard edit page names its dashboard** (#19). The browser tab reads "Edit <name>". The header shows the name, linking to the dashboard's builder, in place of the old `Dashboards / <name> / Edit` trail. Titles come from core's `PhoenixKitWeb.PageHeading.assign_edit/3`, so they are trimmed and translated the way every other PhoenixKit edit page is. A blank name reads "Untitled", although the form never saves one.
- **The Note's rich-text editor has no HTML tab unless the site's editor mode is HTML.** This comes from Leaf 0.15, which core 3.12 and later require, not from this package. Leaf 0.15 also adds a slash menu and table controls.

### Removed

- The module's own `Edit %{name}` msgid. Core's catalogues translate it.

## 0.9.0 - 2026-12-05

### Changed

- **Requires `phoenix_kit >= 3.10.0 and < 4.0.0`** (was `>= 2.65.0`): 3.10.0 is the first core with `PhoenixKitWeb.CSP`, which the new Content-Security-Policy support (below) calls directly. It carries everything else this module calls, so the fallbacks for older cores are gone: the embedded views (`AdminHomeLive`, `ProjectDashboardLive`) take the viewer straight from core's `PhoenixKitWeb.Users.Auth.assign_embedded_current_user/2`, the editor mode from `Settings.get_editor_mode/0`, and module discovery, access checks and the roles list call core without probing for it first. `js_sources/0` now carries `@impl PhoenixKit.Module`.
- **Requires `db_connection >= 2.10.3`**, the security floor for advisory EEF-CVE-2026-133555. It arrives transitively through core's `ecto_sql`, whose `~> 2.9` still admits the vulnerable 2.10.2, and a library's own lock never constrains the host, so the floor is a requirement of this package.

### Fixed

- **The inline `<style>` tags carry the host's `Content-Security-Policy` nonce** (a policy with `style-src 'self' 'nonce-…'`; see core's `guides/content-security-policy.md`): the two canvas-reveal rules (grid and free mode), the builder's fullscreen rules and the note widget's prose override. They read it through the new `PhoenixKitDashboards.Web.CSP.nonce/1`, which reads core's `PhoenixKitWeb.CSP` and renders no attribute when the host sets no nonce.
- **The embedded views restore the page's nonce.** `AdminHomeLive` (core's `/admin`) and `ProjectDashboardLive` (the projects hub tab) are rendered with `live_render/3`, which skips the live session's `on_mount`; they now take the nonces from their embed session (`on_mount PhoenixKitDashboards.Web.CSP`), which the page fills with core's `PhoenixKitWeb.CSP.nested_session/1`.
- **The rich-text widget setting (the Leaf editor in the builder's settings modal) carries both nonces.** It renders as `<.live_component module={Leaf}>` with `script_nonce` and `style_nonce` from `PhoenixKitDashboards.Web.CSP`, so under a nonce-only `script-src` / `style-src` policy the editor's own inline `<script>` and `<style>` execute; with no nonce configured, or on a Leaf older than 0.13.5 (which ignores `style_nonce`), the editor renders exactly as before.
- The module had no inline event handlers and its hook bundle creates no `<style>`/`<script>`; the new `test/csp_inline_tags_test.exs` keeps it that way.

## 0.8.0 - 2026-10-27

### Changed

- **Core pin widened to `>= 2.65.0 and < 4.0.0`:** works with core 3.x (core 3.0 stops creating the module tables; this module's own chain builds its tables). The floor is the first core with the `file_references/0` and `expected_schema/0` callbacks, which now carry `@impl PhoenixKit.Module`.

### Added

- **The module supplies the manifest of its 1 tables** (`expected_schema/0`, `PhoenixKitDashboards.ExpectedSchema`), so `mix phoenix_kit.repair` and `mix phoenix_kit.doctor` check and repair them again, now from the module's own chain instead of core's manifest. Generated from `PhoenixKitDashboards.Migrations` by core's `dev_docs/squash/generate_module_manifest.exs`, never edited by hand. Core uses it from the first release after 2.64.1; before that nothing reads it. Repair is additive (it creates what is missing and reports the rest) and checks the tables only while the database is at the chain's current version. No migration.

## 0.7.0 - 2026-10-24

### Changed

- **Requires `phoenix_kit >= 2.38.0 and < 3.0.0`** (was `~> 2.15`). The
  acting user and the activity log now come from core's
  `PhoenixKitWeb.Actor` and `PhoenixKit.Activity.log/3` (#12). They are no
  longer feature-detected, so the package does not compile against an older
  core. `Web.Helpers.actor_uuid/1`, `scope_actor_uuid/1` and `actor_opts/1`
  keep their signatures and delegate to `PhoenixKitWeb.Actor`. One behaviour
  change: the current scope's user now wins over the
  `:phoenix_kit_current_user` assign, which is core's canonical order.
- **Every dashboards page sets the admin header trail** (#12):
  `Dashboards / <dashboard>` on the builder, `Dashboards / New dashboard`,
  `Dashboards / <dashboard> / Edit` on the settings form (previously titled
  "Dashboard settings"), `Dashboards / Places` and
  `Dashboards / Places / <slot>`.
- Widget contract docs (`PhoenixKitDashboards.Widget`, `NoteWidget`) brought
  up to date (#13): `default_size`/`min_size` are in lattice cells (25px
  nominal, a default layout is 64×36), the `context` assign a widget receives
  (`%{kind => id}`, `%{}` on a context-free dashboard) is documented, and the
  settings-field type now admits the optional `context: "<kind>"` key.
- Dependency refresh: `phoenix_kit` 2.64.1 and its transitive set.

## 0.6.0 - 2026-09-15

### Changed

- **`phoenix_kit_dashboards`' future shape now belongs to a module-owned
  migration chain**, `PhoenixKitDashboards.Migrations`, marker
  `pkd_schema:<N>`, following the canonical dual-reader protocol
  documented by `phoenix_kit_hello_world` and used by `phoenix_kit_boards`/
  `phoenix_kit_web_analytics` (`migrated_version/1` for migration context,
  `migrated_version_runtime/1` for `mix phoenix_kit.update`; `up/1` re-reads
  the version before changing anything). Widths (`title`/`slug`/`scope`) are
  sourced from `PhoenixKitDashboards.Schemas.Dashboard.column_widths/0` — the
  single shape authority — never restated as a second number.

  Ownership unfolds in three phases:

    * **Phase 0 (this release)** — V1 is an **adoption, not a create**:
      core's V133/V139 baseline still creates the table (and its `config`
      column) on every install, and V1 re-asserts that exact shape
      idempotently and stamps the marker. Because no shape changes, core's
      `ExpectedSchema` stays accurate — **no core release is required and
      there is no release-ordering hazard**.
    * **Phase 1 (a future V2+)** — the first real shape change requires
      first adding the altered objects to core's manifest generator's
      `@excluded_exact` and regenerating `ExpectedSchema`, then raising this
      package's core floor to that release.
    * **Phase 2 (a future core baseline squash)** — once core stops creating
      this table for fresh installs, V1's `CREATE TABLE` becomes the only
      thing that ever creates it from scratch, which is why `up/1` already
      ensures `uuid_generate_v7()` (and its `pgcrypto` extension) exist
      rather than assuming core's chain provided them.

  **`down/1` can never drop the table, for any target including 0.** It
  unstamps (or re-stamps) the marker and nothing else: the rows are every
  user's saved dashboard layouts, and on most installs the table is
  core-created. Test-pinned — no statement in either direction may match
  `DROP`/`TRUNCATE`/`DELETE`. There is deliberately no automated uninstall
  path; README.md's new "Removing this module" section gives the operator
  manual SQL instead.

  Existing hosts: upgrade, then `mix phoenix_kit.update`; it generates a
  `dashboards_update_v00_to_v01.exs` migration that stamps `pkd_schema:1` and
  nothing else changes. New hosts and hosts without this module: unchanged.

  This is the first of a planned series of similar module-owned-migration
  adoptions across `phoenix_kit_*` packages that today rely entirely on
  core's versioned chain for their own tables.

### Fixed

- **README "Removing this module" no longer promises what core undoes.**
  While core still owns this table's creation, its `ExpectedSchema` marks the
  table required, so `mix phoenix_kit.repair` recreates a dropped
  `phoenix_kit_dashboards` (empty). The guide now says so, qualifies the SQL
  with the schema prefix, and drops the "clear the marker to stop tracking"
  advice — the next `mix phoenix_kit.update` simply re-stamps it.
- Corrected core-version citations (every adopted index/constraint is core
  V133, not V135) and two misleading comments in the migration tests.
- `migrated_version_runtime/1` is now covered against a real database for a
  foreign table comment, malformed `pkd_schema:` markers, an absent table,
  and an invalid prefix (re-raised, never reported as 0).

## 0.5.0 - 2026-09-11

### Added

- **Dashboard placement slots** (#10). Modules can now declare a **slot** —
  a place a dashboard can be shown, such as a sidebar sub-tab
  (`:module_tab`), a tab rendered inside one of the declaring module's own
  records (`:record_tab`), or the shared admin home page (`:admin_home`) —
  the same duck-typed, zero-dependency style as the widget provider
  contract. An admin binds a **system** dashboard to a slot for an
  audience (everyone, or one role) from a new **Places** screen
  (`/admin/dashboards/places`), with personal/role/everyone resolution
  (`PhoenixKitDashboards.Placements.resolve/3`) and per-viewer "make it
  mine" forking (`Web.Personal`) shared by every surface that renders a
  place.
- **Context binds.** A widget's settings field can declare `context:
  "<kind>"`, letting a placed dashboard resolve that field to "the record
  this page is about" or "mine" instead of a fixed pin — resolved on the
  host side (`PhoenixKitDashboards.Binds`) so no widget needs to change.
  An unresolvable bind always renders an explanatory card, never a
  fallback record.
- **Admin-home slot.** The core admin `/admin` landing page can now embed
  one placed dashboard (`Web.AdminHomeLive`), gated the same way as any
  other `:admin_home` slot.

### Changed

- Raised the `phoenix_kit` floor to `~> 2.15` (was `~> 2.0`). The declared
  `~> 2.0` floor resolved core 2.13.5, whose
  `Settings.update_setting_with_module/3` is arity 3;
  `Placements.write/3` needs the arity-4 version core first shipped in
  2.15.0. Below that floor, `write/3`'s rescue silently swallowed every
  place/unplace/reprioritise call — the whole feature dead on arrival with
  no visible error. `core_pin_conformance_test.exs` now pins the real
  floor by name.

### Fixed

Found and fixed during this PR's own pre-merge quality sweep (see
`dev_docs/reviews/2026-09-11-quality-sweep/CLAUDE_REVIEW.md`):

- The dashboard settings page could re-own a **role** dashboard: it
  gated on `manageable_by?/2`, which only restricts personal boards, so
  any holder of the `dashboards` permission could open a role board they
  don't belong to and save it as their own.
- `role_uuid` was written straight from the request without checking it
  against the real role list.
- Placement **writes** never re-checked the slot's own permission (the
  read path already did); the slot key is a hidden form input, so the
  permission-filtered list was display-only. `set_priority/3` also
  discarded a refusal, so a blocked reorder looked like a silent revert.
- The project-tab viewer adopted `{:dashboard_updated, _}` for whatever
  dashboard it last resolved to and never unsubscribed, so re-pointing a
  project's dashboard could have an edit to the *old* board swap it back
  in.
- Neither off-router-mounted view (`live_render`) applied the locale it
  documented receiving, so their strings fell back to English inside an
  otherwise-translated page.

## 0.4.0 - 2026-08-12

### Added

- **Per-module Gettext i18n (en/et/ru)** (#7). This package now owns a
  `PhoenixKitDashboards.Gettext` backend and its own catalogues under
  `priv/gettext/` (125 msgids per locale). Previously every `gettext` call here
  resolved against core's `PhoenixKitWeb.Gettext`, so the builder, widget
  catalog and sidebar rendered in English whatever the locale, with nowhere to
  add translations for this package. Tab and permission-matrix labels are wired
  through `gettext_backend`/`gettext_domain`, and `translatable_labels/0`
  anchors the four tab labels — declared as plain struct literals that
  `mix gettext.extract` cannot see — so `mix gettext.merge` stops deleting
  them.

  `Web.Helpers.translate_catalog/1` now routes widget catalog data through this
  module's backend as well; the built-in widgets' strings stay anchored by
  `Widgets.__catalog_strings__/0`, and a widget contributed by another module
  passes through unchanged as before.
- **`PGDATABASE` / `PGPOOL` overrides for the test suite** (#8).
  `config/test.exs` reads both from the environment, falling back to the
  previous hardcoded database name and `System.schedulers_online() * 2`.
  Without them the only way to run the `:integration` half of the suite was a
  Postgres role holding `CREATEDB`, which shared and managed instances
  withhold. CI and local runs are unaffected.

### Fixed

- **Dialyzer failed on the new Gettext backend.** Gettext 1.0 + Expo 1.1
  generate a `Gettext.Plural.plural/2` call against Expo's opaque
  `PluralForms` struct inside `use Gettext.Backend`, reported as
  `call_without_opaque`. Added the narrowly-scoped `.dialyzer_ignore.exs` that
  the other `phoenix_kit_*` packages with their own backend already carry, and
  wired `ignore_warnings:` in `mix.exs`.
- **Three slug tests asserted a core contract that no longer exists.** Core's
  `PhoenixKit.Utils.Slug` moved its rule into the `locale_slug` package and
  made romanization unconditional, documenting `:transliterate` as
  accepted-and-ignored. Greek now romanizes (`Καλημέρα` → `kalimera`) instead
  of falling back, `є` maps to `ye` rather than `ie`, and core's un-optioned
  default no longer returns `""` for Cyrillic. The expectations now track
  core's actual output, the fallback case uses CJK (which still has no
  romanization), and the guard that mattered — that this module delegates to
  core instead of regrowing its own ASCII-only pipeline — is asserted directly.
  These predated this release; `mix precommit` here runs no tests, so they went
  unnoticed.

### Changed

- Dependency updates: `phoenix` 1.8.11, `beamlab_ex_aws_sqs` 5.0.1, `hackney`
  4.7.4 and the transitive set.

## 0.3.1 - 2026-08-11

### Changed

- Dependency updates: `phoenix_kit` 2.2.0 and the transitive set it pulls
  (`phoenix` 1.8.10, `hackney` 4.7.3). No source changes in this package.

## [0.3.0] - 2026-08-10

### Changed

- **⚠️ Requires `phoenix_kit ~> 2.0`.** The core pin moved to `~> 2.0`, so this
  release no longer resolves against core 1.7.

  Core 2.0.0 squashes the migration chain into a single `V135` baseline and makes
  V135 the chain's floor: `mix ecto.migrate` now *refuses* on a database below it
  rather than migrating. Check `mix phoenix_kit.status` **before** upgrading. A
  host below V135 must install `phoenix_kit 1.7.236` — the migration bridge, the
  last release carrying the full pre-squash chain — migrate until the reported
  version is at least V135, and only then move to 2.0.

  This package does not call migration internals, so the change is the pin
  itself.

## [0.2.3] - 2026-08-09

### Added

- **Read-only project-tab viewer** (`Web.ProjectDashboardLive`): this module is
  now a *project-extension provider* for the `phoenix_kit_projects` hub via the
  duck-typed `phoenix_kit_project_extensions/0` (plain maps — neither package
  depends on the other). A project links ONE shared dashboard and renders it live
  and read-only as a project tab, with an explanatory card for the
  unconfigured / missing / not-shared states.
- `Dashboards.list_system/0` and `PhoenixKitDashboards.project_dashboard_options/0`
  — the shared-dashboard pool behind the project's link picker.
- `readonly` + `id_prefix` attributes on `BuilderComponents.grid_mode/1`,
  `free_mode/1` and `widget_card/1`: the same fitted board with no drag/resize
  hooks and no card chrome, and unique DOM ids when it renders inside another page.

### Changed

- `Schemas.Dashboard.slugify/1` now delegates to core's `PhoenixKit.Utils.Slug`
  **with `transliterate: true`** instead of a local ASCII-only pipeline. A
  Cyrillic title used to strip to an empty slug — which callers read as "no slug
  yet" and regenerate on every save — and Latin diacritics lost their base
  letters. `"Видеопродакшн"` → `"videoprodakshn"`, `"Übung Café"` →
  `"ubung-cafe"`. Scripts core does not romanize (Greek, CJK) still reduce to the
  `"dashboard"` fallback; the slug is a readability aid, not an identifier.

### Fixed

- Provider discovery dropped widgets on a cold VM: `function_exported?/3` returns
  `false` for a module that has not been loaded yet *without loading it*, so a
  discovered provider's widgets were silently missing from the catalogue until
  something else happened to touch the module. `Registry` and the project tab's
  embed-identity resolution now both `Code.ensure_loaded?/1` first.
- `Dashboards.resolve_items/3` could leak string `"w"`/`"h"` spans from a
  legacy/tampered row into the render contract; spans are now floored to
  integers at resolution (`x`/`y` deliberately left uncoerced — their
  integer-ness is the placed-vs-order-only discriminator).
- The empty-board hint told read-only viewers to "Add widgets from the panel on
  the right" — a panel the project tab does not have.

## [0.2.2] - 2026-07-19

### Fixed

- `Dashboards.place_at_cell/5` (a grid drag-to-cell drop) coerced a
  legacy/tampered string `"h"` only for its row-bound clamp but persisted just
  `x`/`y`/`w`, so the string span survived every drag. It now persists the
  coerced `"h"` too (matching `resize_instance/7` / `grow_on_layout/5`), healing
  the stored placement.
- Both regression tests added in 0.2.1 for the legacy-span coercion fixes were
  committed unverified (no PostgreSQL in the review environment) and failed
  against a real DB: the `place_widget_grid/5` one via the persistence gap
  above, the view-switch-growth one via a setup that placed the clock on an
  occupied cell and couldn't trigger growth. The latter was redesigned to
  actually reach the guarded path and pin the `ArithmeticError`.
- `mix.exs` `source_ref` pointed ExDoc source links at non-existent
  `v`-prefixed tags; the repo tags bare version numbers. Corrected, along with
  the stale core-pin floor comments in `mix.exs`/`AGENTS.md` (the floor has
  been `~> 1.7.189` since `PhoenixKit.SchemaPrefix`).

## [0.2.1] - 2026-07-18

### Changed

- Resolved the 15-finding 2026-07-16 code review: touch drag-out pointer-capture
  loss, pixel-canvas resize rubber-band, mixed-type numeric coercion in grid
  math, clock-widget size docs, dead/unwired API removal, permission-check
  consolidation onto `Web.Helpers.viewable_by?`/`manageable_by?`, registry cache
  invalidation on enable, context↔LiveView geometry duplication collapsed into
  `Lattice`/`Sizing`/`Grid`.
- `builder_live.ex` (2028→991 lines): presentational layer extracted to the new
  `Web.BuilderComponents`.
- `dashboards.ex` (1503→1459 lines): pure helpers extracted to `Layouts`; the
  packer consolidated onto `Grid.slot/5` + `Grid.pack/4`, with `Grid.compact/3`
  kept as a distinct size-preserving reflow (a multi-AI re-review caught and
  fixed a regression where the two briefly shared code and `compact` started
  silently rewriting a caller's stored `h`).
- `bp`/"tier" vocabulary renamed to `layout_id`/"layout" throughout (the JSONB
  storage key stays `"bp"` for back-compat).
- JS collision math (`rectsOverlap`/`fitSpan`) deduped, pinned against
  `Grid.fit_size/8` via a Node test harness.
- Converted ~109 call sites from `Gettext.gettext(PhoenixKitWeb.Gettext, "...")`
  to the `gettext/1` macro idiom (compile-time extraction); pure syntax change,
  identical msgids.

### Fixed

- `Dashboards.place_at_cell/5` (a grid drag-to-cell drop) crashed with
  `ArithmeticError` on a widget instance carrying a legacy/tampered string
  span (`"h" => "4"`) — `Layout.placement/2`'s `"w"`/`"h"` were used in
  arithmetic without the `Lattice.to_int/2` coercion every other geometry call
  site applies.
- `Dashboards.grow_on_layout/5` (a widget view switch that raises the view's
  minimum size) had the same gap and could likewise crash with
  `ArithmeticError` on a legacy string `"w"`.
- `Dashboards.resize_instance/7` passed an uncoerced `"h"` into
  `Grid.fit_size/8`, silently discarding a legacy/tampered stored height
  instead of using it.
- A widget-count caption in `DashboardsLive` used the runtime
  `Gettext.ngettext/4` form, left over from the gettext idiom conversion above
  — invisible to `mix gettext.extract`, so it could never gain a translation.
  Converted to the `ngettext/3` macro.

## [0.2.0] - 2026-07-16

### Added

- **Screenful lattice grid model**: replaces fixed device-tier breakpoints
  (TV/Desktop/iPad/Phone) with user-defined named layouts, each a `cols × rows`
  grid on a gapless 25px square-cell lattice representing exactly one
  screenful — nothing scrolls. Layouts are managed as a tab strip
  (add/rename/delete/duplicate) with numeric dimension inputs and a
  "Fit screen" button.
- **Fully live dashboards**: every mutation broadcasts over a per-dashboard
  PubSub topic, so any open session (e.g. a wall-mounted display) re-renders
  instantly on a concurrent edit and navigates away on delete.
- **Optimistic concurrency**: a monotonic `config["rev"]` compare-and-swap
  (no schema migration) refuses stale writes instead of silently clobbering a
  concurrent edit; the builder re-syncs automatically.
- **Display mode**: fullscreen now hides all edit chrome and auto-hides the
  cursor after idle; the refresh loop pauses while the tab is hidden so a
  backgrounded display doesn't fast-forward its clocks on return.
- **Host-app widgets**: any host application can contribute widgets via
  `config :phoenix_kit_dashboards, widget_providers: [...]`, using the same
  `phoenix_kit_widgets/0` contract as a PhoenixKit module.
- **Per-layout widget views**: a widget's render variant (detailed/compact/…)
  is chosen per layout and honored verbatim at any size via container-query
  self-fit sizing.
- Dedicated create/edit page (`DashboardFormLive`) replacing the old create
  modal.

### Changed

- Pixel-canvas dashboards brought up to the lattice-era polish (native fit,
  fill-to-container scaling, restack z-order).
- Manage page trimmed to list/create/clone/delete now that metadata editing
  lives on its own page.

### Fixed

- Hardened the module against a multi-AI security/quality review: re-authorize
  every builder event and form save, scope-gate add-widget paths, validate
  settings/view input to prevent bricking, bound pixel coordinates, gate
  module-stats on module access, and isolate provider discovery from crashes.
- `Grid.first_free/4` ignored a layout's actual row count (scanned to a
  hardcoded 160-row cap), letting a new widget seed below the visible
  screenful on a full small layout instead of triggering the documented
  below-the-fold fallback.
- `DashboardsLive` had no catch-all `handle_event`, unlike its sibling
  LiveViews — an unrecognized event crashed the process.
- `DashboardFormLive` treated a concurrent-edit `{:error, :stale}` as a
  generic save failure instead of resyncing.
- The `DashboardVisibility` JS hook didn't sync the refresh-pause state for a
  dashboard that mounts already in a background tab.

## [0.1.0] - 2026-06-12

### Added

- Initial scaffold of the Dashboards module.
- `PhoenixKit.Module` integration: auto-discovery, admin tab, permission,
  enable/disable.
- Backing `phoenix_kit_dashboards` table added as core PhoenixKit migration V133
  (modules do no DDL of their own).
- Widget provider contract — any module exposes widgets via a plain-map
  `phoenix_kit_widgets/0` (`PhoenixKitDashboards.Widget`).
- `PhoenixKitDashboards.Registry` — runtime discovery and a cached widget
  catalog (built-ins ∪ providers), filtered by module enablement and permissions.
- Built-in widgets: Note, Clock, Module stats.
- `phoenix_kit_dashboards` table + schema + context, with personal and
  system/shared dashboard scopes and a JSONB `layout` of widget instances.
- Manage page (`DashboardsLive`) and a gridstack-style 2D grid builder
  (`BuilderLive`) with add/remove, drag/resize persistence, and a
  schema-generated per-widget settings form.
