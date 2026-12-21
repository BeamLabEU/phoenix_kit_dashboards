# PR #14 — permission sweep: review record

> The findings are Grok's (both rounds), so this file is `GROK_REVIEW.md`
> (renamed from `CLAUDE_REVIEW.md` on 2026-12-21). It was written down by the
> PR author, and Claude checked each finding against the code before it was fixed.

**Author:** Max Don (with Claude)
**Reviewers:** grok (both rounds); findings checked against the code by Claude before fixing
**Verdict:** every confirmed finding fixed in this PR, each with a test that fails when the fix is reverted.

The sweep's rules: a sub-key `<base>.<sub>` is checked with `Scope.can?/2` in `mount/3` and every write
event against the live scope; new sub-keys are backfilled once to current base-key holders, with the
flag set only after every grant succeeded. Round 1 reviewed the whole change, round 2 only the fixes.

## Findings

- BUG-MEDIUM — backfill trusted a swallowing lookup → fixed; round 2: checked, sound.
