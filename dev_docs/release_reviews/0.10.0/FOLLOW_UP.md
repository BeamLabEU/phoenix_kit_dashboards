# Follow-up: 0.10.0 release reviews

0.10.0 was released on 2026-12-21 from `11287e6`. The findings below are from
`VIBE_REVIEW.md` and were resolved after the release, in the commit that adds
this file.

| Finding | Resolution |
|---|---|
| 1. "Cache settings unavailable" warnings in the test log | **Open, in core.** Its cache write paths log without the test-mode guard the read paths have. Nothing to change here. |
| 2. "redefining module" warnings at suite start | **Fixed.** `test_helper.exs` no longer requires `test/support`, which Mix already compiles. |
| 3. The form page's in-page `<h1>` and `max-w-xl` container | **Fixed.** The page uses the `max-w-5xl` container. The heading and its back arrow are gone; the admin header has the title and the link to the library. A test covers the missing `<h1>`. |
| 4. Weak assertion in `builder_live_test.exs` | **Fixed.** The test asserts the refusal message itself. |
| Test reads assigns through `:sys.get_state` | **Open.** Needs a harness that renders core's admin header. |

Also fixed: two ExDoc warnings seen while publishing (a link to the hidden
`PhoenixKitDashboards.ExpectedSchema`, and an unqualified
`Registry.visible_for_scope?/2`).
