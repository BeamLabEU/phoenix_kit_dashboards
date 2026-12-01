# PR #17 — db_connection 2.10.3 (EEF-CVE-2026-133555): review record

**Author:** Tymofii Shapovalov (timujinne)
**Reviewer:** Mistral Vibe
**Status:** Merged (commit `26dbb69`, merged in `02cbd70`)
**Date:** 2026-12-01

## What the PR does

One lock entry: `db_connection` 2.10.2 → 2.10.3, the release carrying the fix for security
advisory EEF-CVE-2026-133555. Verified against the diff: the lock hunk is exactly that one
line, no other package moved, and `mix hex.audit` reports no retired or advisory packages.

## Findings

- **IMPROVEMENT - HIGH — a lock-only bump does not remediate hosts.** A library's
  `mix.lock` constrains only this repo's own build. A host app resolves its own lock, where
  db_connection arrives transitively via `phoenix_kit → ecto_sql → db_connection "~> 2.9"`;
  `~> 2.9` still admits the vulnerable 2.10.2, and nothing in the requirement graph forced
  the fix (checked `mix.exs` of this repo, `deps/phoenix_kit/mix.exs` and
  `deps/ecto_sql/mix.exs`: none name db_connection). A host with a stale lock keeps the
  vulnerable version no matter what this repo locks.
  **Fixed:** `mix.exs` now declares `{:db_connection, ">= 2.10.3"}`, so every resolution
  that includes `phoenix_kit_dashboards` lands on >= 2.10.3 (or fails loudly if something
  demands lower). `mix deps.get` leaves the lock untouched (2.10.3 already satisfies it),
  `mix deps.unlock --check-unused` and `mix hex.audit` stay clean. AGENTS.md's "Depends
  on" line documents the floor and why it is a requirement rather than a lock entry.

- No code findings: the change touches no `.ex` file.

## Verification

- `git show 26dbb69` — single-line lock diff, checksum matches the 2.10.3 Hex release.
- Lock-wide comparison of `1f048b6` ("Lib upgrades"): 18 entries changed, all upgrades,
  none removed, none added — no silent downgrades riding along.
- `mix deps.unlock --check-unused`, `mix hex.audit` — clean.
- Full gate after the fix: `mix format --check-formatted`, `compile --force
  --warnings-as-errors`, `credo --strict`, `mix test` (435 tests, 0 failures), dialyzer —
  all green.
