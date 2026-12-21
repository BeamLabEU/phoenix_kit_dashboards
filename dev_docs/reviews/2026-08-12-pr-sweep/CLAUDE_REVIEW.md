# Claude Review — 2026-08-12 PR sweep (PR #7, PR #8)

Reviewed 2026-08-12 as part of the ecosystem PR sweep. Both merged into `main`,
released in 0.4.0 (`b1b7c6c`). Split on 2026-12-21 into one file per PR, as
`dev_docs/README.md` asks; this file keeps the summary and the fix that
belongs to neither PR.

- PR #7: `dev_docs/pull_requests/2026/7-per-module-gettext-i18n/CLAUDE_REVIEW.md`
- PR #8: `dev_docs/pull_requests/2026/8-shared-test-db-env/CLAUDE_REVIEW_2026-08-12.md`

**Verdict: both APPROVED**, with one gate failure introduced by #7 that had to
be fixed before release (in the PR #7 file), plus three pre-existing test
failures repaired (below).

## Fixed on `main`: three slug tests encoded a core contract that no longer exists

Pre-existing, unrelated to either PR, and not caused by this sweep's dependency
update — `mix.lock` moved only `phoenix`, `hackney`, `h2`, `webtransport` and
`beamlab_ex_aws_sqs`; neither `phoenix_kit` (2.2.0) nor `locale_slug` (0.2.0)
changed, and neither PR touched `test/slug_generation_test.exs`.

The cause is core. `PhoenixKit.Utils.Slug` moved its rule into the
`locale_slug` package and **made romanization unconditional**, documenting
`:transliterate` as accepted-and-ignored for source compatibility. Three
assertions written against the old behavior broke:

| Assertion | Was | Now |
|---|---|---|
| `Slug.slugify("Видеопродакшн")` | `""` | `"videoprodakshn"` |
| `Dashboard.slugify("Проєкт Огляд")` | `"proiekt-oglyad"` | `"proyekt-oglyad"` |
| `Dashboard.slugify("Καλημέρα")` | `"dashboard"` | `"kalimera"` |

The middle one is a mapping change (`є` → `ye`, not `ie`); the other two are
scope changes — core's default now romanizes, and Greek is covered where it
previously fell through.

Repaired rather than deleted, because one of the three was load-bearing. Its
original purpose was to prove that passing `transliterate: true` was what made
the delegation work — if the option were dropped, Cyrillic would slug to `""`
and callers reading empty as "no slug yet" would regenerate on every save. That
premise is gone: no option choice can bring the empty slug back. So the
assertion now guards what is still true and still worth protecting — that this
module *delegates* to core rather than regrowing its own ASCII-only pipeline —
by asserting `Dashboard.slugify(title) == Slug.slugify(title)` across the
romanizable scripts, and that none of them hits the `"dashboard"` fallback.

The fallback test moved to CJK (`日本語のダッシュボード`, `中文`), verified to
still yield `""` from core — core sets `fallback: :empty` deliberately, so an
unromanizable script never emits native script into a path this codebase
assumes is ASCII. Greek moved into its own romanization test. Every replacement
expectation was taken from the actual output of the installed core, not
guessed.

**Why this went unnoticed:** `mix precommit` in this repo is `compile
--warnings-as-errors` + `deps.unlock --check-unused` + `quality.ci` — it runs
no tests, and these three are not database-gated, so they fail on any machine.
Worth running `mix test` in this repo's release path, not only `precommit`.
