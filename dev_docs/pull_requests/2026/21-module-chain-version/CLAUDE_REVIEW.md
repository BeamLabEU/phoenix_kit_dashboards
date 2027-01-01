# PR #21: Read the migration version through core's ModuleChain

- **Author:** mdon
- **Reviewer:** Claude
- **Date:** 2027-01-01
- **Reviewed at:** `2b2893d`, merged onto `main` at `07b4d68`, against core 3.15.0 from Hex

**Verdict: merged, with the follow-up below in the next commit.** The change to
`lib/` is correct. What was missing was everything that depended on the core
release: the floor, the test tag, and the guide.

## Checked

- **The same version is read for every marker** the old reader knew, on a real
  database: no table, no comment, `pkd_schema:1/0/-1`, trailing space, a bare
  number, prose.
- **Options keep their shapes**: keyword list, map, `prefix: nil`, no prefix.
  `up/1` and `down/1` pass their own map, `:version` included, and it is ignored
  by the reader as before.
- **The raise is handled by its callers.** Core's `Migrations.Modules` reports a
  raising coordinator as unreadable, and `mix phoenix_kit.update` writes no
  migration for it.
- **Prefix rules are unchanged**: `ModuleChain.prefix!/1` calls the same
  `Helpers.validate_prefix!/1`. The removed fallback for an older core could no
  longer run.

## Findings

### IMPROVEMENT - HIGH: the floor still admitted a core without ModuleChain (fixed)

`>= 3.14.1` resolves on a host whose core has no such module. It compiles with a
warning, then `mix phoenix_kit.update` and every `up/1` fail. The PR says to
raise the floor at merge: now `>= 3.15.0 and < 4.0.0`, in `mix.exs`, the
conformance test and `AGENTS.md`.

### IMPROVEMENT - MEDIUM: the version tests never ran by default (fixed)

They were tagged `:needs_unreleased_core` and excluded in `test_helper.exs`. Core
3.15.0 is released; the tag and the exclusion are gone.

### IMPROVEMENT - MEDIUM: the one behaviour that changed had no test (fixed)

Nothing here showed that a failed read raises. Two tests do now: a repo that
answers an error, and one whose pool has exited. Both expect `UnreadableError`.

### IMPROVEMENT - MEDIUM: `AGENTS.md` described the old reader (fixed)

It still said the runtime reader rescues to `0`.

### NITPICK: the marker was still written by hand (fixed)

Reading went through core, writing did not. Both directions now use
`ModuleChain` with one `@marker`. The SQL is the same text; the exact-statement
tests pass unchanged. The two guarded constraints of V1 stay as they are: their
text is pinned by those tests, and a released version gains nothing from
changing.

### NITPICK: the stated risk does not apply to this module (no change)

The PR and its commit message say a wrong `0` led to a migration "whose rollback
drops the tables". Here `down/1` never drops the table. A wrong `0` cost a
redundant migration file. Raising is still the better answer.

## Verification

See `dev_docs/reviews/2027-01-01-core-3.15.0/CLAUDE_REVIEW.md`.
