# PhoenixKitDashboards

Customizable dashboards for [PhoenixKit](https://github.com/BeamLabEU/phoenix_kit).

Compose dashboard pages from **widgets** contributed by any PhoenixKit module.
A widget is a self-contained `Phoenix.LiveComponent`.

- **A grid dashboard fills the page's width and grows downward.** Its columns
  divide the board's width and its rows are a real 25px (up to 45px when a tall
  window has room), so the page scrolls and nothing shrinks.
- **Each board has an arrangement per screen size**: Computer, iPad and Phone,
  plus custom ones (e.g. "Wall TV"). A viewer gets the one that fits the board's
  width, chosen in CSS alone. A size nobody has arranged is derived from
  Computer. `?layout=<id>` opens one size, handy for a wall display.
- **Widgets stay where they are dropped.** What they land on moves down, nothing
  moves up, and **Tidy up** closes the gaps on request. The drag preview shows
  exactly the layout the drop stores.
- **A pixel canvas** is the second dashboard type: exact-px placement, with
  deliberate overlap via z-order.

Both are **server-rendered** and work without JavaScript through the settings
modal; dragging, resizing and dragging from the catalog are enhancements from the
module's own hooks (`js_sources/0`). Dashboards are personal, shared with
everyone, or shared with a role.

## Installation

Add to your PhoenixKit host app's `mix.exs`:

```elixir
{:phoenix_kit_dashboards, "~> 0.11"}
```

Run `mix deps.get`, then apply migrations with `mix phoenix_kit.update`. The
`phoenix_kit_dashboards` table was originally created by core PhoenixKit
migrations **V133**/**V139**; its future shape is now owned by this package's
own migration chain (`PhoenixKitDashboards.Migrations`, marker
`pkd_schema:<N>`), which `mix phoenix_kit.update` discovers and runs
alongside core's.

The module auto-discovers — a **Dashboards** tab appears in the admin sidebar.

### Removing this module

There is deliberately **no automated uninstall**. `PhoenixKitDashboards.Migrations.down/1`
never drops `phoenix_kit_dashboards` or any row in it, for any target
version — a host that merely removes this dependency from `mix.exs` has not
consented to deleting every user's saved dashboards, and a migration whose
result depended on which packages happen to be compiled in would be
nondeterministic (it would break core's manifest, chain hash, and squash
verification). Removing the data is therefore a deliberate, manual operator
step — remove `:phoenix_kit_dashboards` from `mix.exs` first, then run
(substituting your PhoenixKit schema prefix for `public`):

```sql
-- Only if you actually want every dashboard (personal, system, and role)
-- gone for good.
DROP TABLE public.phoenix_kit_dashboards;
```

While core's baseline still creates this table (it does today), core's
`ExpectedSchema` manifest lists it as required: `mix phoenix_kit.doctor` then
reports it missing, and `mix phoenix_kit.repair` recreates it — **empty**. The
rows are gone either way; only the empty table comes back.

To keep the rows (e.g. you plan to reinstall the module later), simply leave
the table alone. The `pkd_schema:<N>` marker is inert once the module is gone,
and on reinstall it correctly reads as already adopted. Clearing it achieves
nothing: while the module is installed, the next `mix phoenix_kit.update`
re-stamps it.

## Routes

| Path | LiveView | Purpose |
|------|----------|---------|
| `/admin/dashboards` | `DashboardsLive` | Manage page — list / create / delete dashboards |
| `/admin/dashboards/:uuid` | `BuilderLive` | The 2D grid builder for one dashboard |
| `/admin/dashboards/kit` | `KitLive` | The widget kit: every component and widget at each box size, light and dark (needs `dashboards.manage`) |

Paths honor the host's PhoenixKit URL prefix + locale via
`PhoenixKitDashboards.Paths` — never hardcode them.

## Settings keys

| Key | Default | Meaning |
|-----|---------|---------|
| `dashboards_enabled` | `false` | Master enable/disable toggle (set via the admin Modules page or `enable_system/0` / `disable_system/0`) |

## Exposing widgets from your module

Any module contributes widgets by defining `phoenix_kit_widgets/0` returning
plain maps. **No dependency on `phoenix_kit_dashboards` is required** — the
dependency arrow stays one-way (data modules know nothing about dashboards):

```elixir
def phoenix_kit_widgets do
  [
    %{
      key: "emails.deliverability",        # globally unique, namespaced
      name: "Deliverability",
      description: "Bounce / complaint rates over time",
      icon: "hero-envelope",
      module_key: "emails",                # gates visibility by enablement + permission
      component: PhoenixKitEmails.Widgets.DeliverabilityLive,  # a Phoenix.LiveComponent
      # Lattice units: w in columns of the layout (64 by default), h in 25px rows.
      default_size: %{w: 16, h: 8},
      min_size: %{w: 8, h: 4},
      settings_schema: [
        %{key: "window", type: :select, label: "Window",
          options: ["7d", "30d", "90d"], default: "30d"}
      ]
    }
  ]
end
```

The widget's `:component` LiveComponent receives `:settings` (its per-instance
customizations), `:view` (the selected render variant, or `nil`), `:size`
(`%{w:, h:}` — the instance's current span, for density-aware rendering) and
`:scope` (the current user's scope) as assigns. Widgets with live data declare
`refresh_interval` (ms, floored to 1s) and are re-`send_update/2`d by the host.
See `PhoenixKitDashboards.Widgets.NoteWidget` for the smallest reference
component, `Widgets.ClockWidget` for the full view/size/settings shape, and
`PhoenixKitDashboards.Widget` for the whole contract.

## Exposing widgets from the host app

The host app contributes widgets the same way without being a PhoenixKit
module — declare provider modules in config:

```elixir
# config/config.exs
config :phoenix_kit_dashboards, widget_providers: [MyAppWeb.Widgets]
```

Each listed module exports the same `phoenix_kit_widgets/0` plain-map
contract as above. A host widget without a `module_key` is always offered in
the catalog; set one to gate it on that module's enablement and permission
like any module widget. Call `PhoenixKitDashboards.Registry.refresh/0` after
changing the config at runtime.

## Architecture

| Module | Responsibility |
|--------|----------------|
| `PhoenixKitDashboards.Widget` | Widget **type** struct + the plain-map provider contract |
| `PhoenixKitDashboards.Registry` | Runtime discovery + cached catalog (built-ins ∪ providers), filtered by enablement & permissions |
| `PhoenixKitDashboards.Widgets.*` | Built-in widgets (Note, Clock, World clock, Countdown, Module stats) |
| `PhoenixKitDashboards.Components`, `Charts`, `Format` | The parts widgets are built from: the card and its states, live times, figures and charts, numbers and money |
| `PhoenixKitDashboards.Schemas.Dashboard` | Dashboard schema — JSONB `layout` of widget instances (table created by core migration V133) |
| `PhoenixKitDashboards.Dashboards` | Context: CRUD + clone, layout persistence, add/remove/reorder/resize/move widget, configure (settings+view), layout mode + zoom |
| `PhoenixKitDashboards.Web.DashboardsLive` | Manage page (list / create personal·shared·role / clone / delete) |
| `PhoenixKitDashboards.Web.BuilderLive` | The server-rendered grid builder — grid + free/pixel modes, resize, live-refresh loop |

## Status

In place: the provider contract (**view variants + size-awareness + live
`refresh_interval`**), discovery, persistence, the Phoenix-first server-rendered
grid with **two layout modes** — a **grid** that fills the page's width (explicit
cells, free placement, an arrangement per screen size, resize snaps to cells and
pushes its neighbours down) and a **free pixel canvas** (drag + resize
anywhere, exact px, no snapping, zoom to fit) — **corner-drag resize** (pixel-smooth;
size inputs in the Settings modal as the no-hook fallback), **personal / shared / by-role authoring +
per-user cloning**, **live refresh** (host `send_update` loop; the projects widgets poll;
clocks and countdowns are kept by the browser), activity logging, and the full DB/LiveView test
harness. `phoenix_kit_projects` ships **five** real widgets (projects board,
workload, single-project status, ongoing tasks, schedule) — the first provider.

Remaining:

- **More widget providers**: beyond the built-ins + projects, other modules can
  emit widgets via `phoenix_kit_widgets/0`.
- **PubSub push refresh**: refresh is interval-based today; per-topic PubSub push
  (vs polling) is an optimization.
- **Dynamic settings selects**: single-project widgets pick a project via a
  free-text setting (the settings schema is static); a dynamic picker is a
  follow-up.
