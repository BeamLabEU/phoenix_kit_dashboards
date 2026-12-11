# PR #17 — Update db_connection to 2.10.3 (EEF-CVE-2026-133555)

- **Author:** timujinne
- **Merged as:** `26dbb69` (merge `02cbd70`)
- **Reviewer:** Claude (post-merge, reviewed 2026-12-11)
- **Files:** `mix.lock` (one entry).

## Summary

One lock entry, `db_connection` 2.10.2 → 2.10.3. No `.ex` file changed.

## Findings

None of my own. The one real gap, that a library's lock never constrains a
host, was found by Mistral and fixed in `b87619a`. Re-checked on today's main:

- `mix.exs` declares `{:db_connection, ">= 2.10.3"}` and the lock holds 2.10.3.
- The floor is still needed. Nothing else in the graph names a fixed release:
  `ecto_sql` 3.15.0 and `postgrex` both require `~> 2.9`, which admits 2.10.2,
  and core 3.11.0 does not name db_connection at all.
- The floor has no upper bound of its own; `~> 2.9` from `ecto_sql` supplies
  one, so it cannot pull a 3.x in.
- `mix deps.unlock --check-unused` and `mix hex.audit` are part of
  `mix precommit` and pass (see the gate run recorded in
  `../19-edit-page-heading/CLAUDE_REVIEW.md`).
