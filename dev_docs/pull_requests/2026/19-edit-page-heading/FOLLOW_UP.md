# Follow-up

The PR was merged as `60bc51d` on 2026-12-11, at the reviewed head `e08e6e0`,
with no changes.

- **Header link to the builder: open.** `page_heading` is in core's main but not
  in a released core. Until that release, the edit page has no header link back
  to the builder.
- **The three nitpicks: open**, for when this module's core floor carries
  `page_heading` (switch to `PhoenixKitWeb.PageHeading.assign_edit/3`, assert on
  the rendered header, drop the redundant `page_crumbs` assigns).

## 2026-12-20: resolved for 0.10.0 (core floor raised to 3.13.0)

Core 3.12.0 shipped `page_heading` and `PhoenixKitWeb.PageHeading`. The floor is
now 3.13.0, so every supported core has both.

- **Header link to the builder: resolved.** Every supported core renders
  `page_heading` with `page_heading_path` as a link to the builder.
- **`assign_edit_titles/2` copy of core's helper: resolved.** The form calls
  `PhoenixKitWeb.PageHeading.assign_edit/3`. Both differences we noted now
  follow core: the name is trimmed, and a blank name reads "Untitled". A blank
  name still cannot be saved. The module's `Edit %{name}` msgid is gone,
  because core translates it.
- **Redundant `page_crumbs` assigns: resolved.** Only the one in `mount/3`
  remains.
- **Assigns read out of the process in the test: still open.** The test
  harness's layout (`test/support/test_layouts.ex`) renders no admin header, so
  there is still nothing rendered to assert on. Closing this needs a harness
  that renders core's `LayoutWrapper.app_layout/1`.
