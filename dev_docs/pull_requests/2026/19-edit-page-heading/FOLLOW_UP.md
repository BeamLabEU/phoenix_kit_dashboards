# Follow-up

The PR was merged as `60bc51d` on 2026-12-11, at the reviewed head `e08e6e0`,
with no changes.

- **Header link to the builder: open.** `page_heading` is in core's main but not
  in a released core. Until that release, the edit page has no header link back
  to the builder.
- **The three nitpicks: open**, for when this module's core floor carries
  `page_heading` (switch to `PhoenixKitWeb.PageHeading.assign_edit/3`, assert on
  the rendered header, drop the redundant `page_crumbs` assigns).
