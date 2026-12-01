# Follow-up

Constrained each check to the helper call in its own attribute and added a regression assertion for a neighboring attribute. Kept the lockfile from main to preserve newer unrelated packages.

Mistral Vibe (2026-12-01): documented in the test why the `@tag(skip: …)` is deliberately
next-test-only (`@tag`, not `@moduletag`) — the no-nonce backwards-compat test must keep
running on floor core/Leaf versions. Added the missing CHANGELOG bullet for the Leaf
`script_nonce`/`style_nonce`. Verified against installed core 3.10.0 / Leaf 0.13.7 that
`Web.CSP`'s feature detection and the live-component attr claim both hold. See
`MISTRAL_REVIEW.md`.
