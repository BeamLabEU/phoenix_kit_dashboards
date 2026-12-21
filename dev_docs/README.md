# dev_docs

Notes for people and agents working on this repository: reviews, plans,
handoffs, investigations. The layout follows core's (`phoenix_kit`'s
`dev_docs/README.md`). Nothing here is published: the Hex package is
`lib priv .formatter.exs mix.exs README.md CHANGELOG.md LICENSE` (`package/0`
in `mix.exs`). A document that a host application needs goes into `README.md`
or the moduledocs.

## Where a document goes

| Folder | What | Name |
|--------|------|------|
| `pull_requests/` | One folder per pull request, and nothing else. The only folder with a year level. | `{year}/{pr_number}-{slug}/{AGENT}_REVIEW.md` |
| `release_reviews/` | A review of everything since the last release, made before the next one. | `{version}/{AGENT}_REVIEW.md` |
| `reviews/` | Every other review: direct commits, a batch of merges, a topic, a week. | `{YYYY-MM-DD}-{topic}/{AGENT}_REVIEW.md` |
| `handoffs/` | A note for whoever picks the work up next: a session handoff, or a bug report or spec sent by a host application or a module. | `{YYYY-MM-DD}-{topic}.md` |
| `plans/` | The design of a change, written before or during it. | `{YYYY-MM-DD}-{topic}.md` |
| `investigations/` | The diagnosis of one bug or failure mode. | `{YYYY-MM-DD}-{topic}.md` |
| `audits/` | A pattern checked across the whole codebase at one date. | `{YYYY-MM-DD}-{topic}-audit.md` |
| `guides/` | How a part of the module works, for contributors. `AGENTS.md` links to them. | `{YYYY-MM-DD}-{topic}.md` |

Create a folder when its first document is written. Nothing else is kept
directly in `dev_docs/` except this README (and a `todos.md`, if one is
started). A note that fits no folder is a handoff.

## Reviews

- **Each agent writes its own file** (`CLAUDE_REVIEW.md`, `CODEX_REVIEW.md`,
  `GEMINI_REVIEW.md`, …) and never edits another agent's. Agents reviewing the
  same thing share the folder. `FOLLOW_UP.md` in that folder records how the
  findings were resolved.
- **A release review** is filed under the version it is for, written bare like
  the tags: `release_reviews/0.10.0/`. When the same agent reviews the same
  release a second time, the later file carries the date:
  `CLAUDE_REVIEW_2026-12-21.md`.
- **A review with no release and no single PR** is filed by the day of the
  review: `reviews/2026-07-16-library-code-review/`. No year level: only
  `pull_requests/` has enough entries to need one.
- **A review of several PRs at once** writes one file per PR under
  `pull_requests/`, and its summary under `reviews/`.
- **Severities:** `BUG - CRITICAL/HIGH/MEDIUM`, `IMPROVEMENT - HIGH/MEDIUM`,
  `NITPICK`.

## Moving a document

`git mv` it, then `git grep` the old path and fix every link to it: reviews,
plans, `AGENTS.md`, `CHANGELOG.md`, and comments in `lib/` and `test/`.
