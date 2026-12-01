# Follow-up

Main already carries the reviewed change.

Mistral Vibe (2026-12-01): a lock-only bump never constrains a host — db_connection arrives
via `phoenix_kit -> ecto_sql -> "~> 2.9"`, which still admits 2.10.2. Added a
`{:db_connection, ">= 2.10.3"}` requirement in `mix.exs` so every resolution including this
package lands on the fixed release; lock unchanged, `hex.audit` clean. See
`MISTRAL_REVIEW.md`.
