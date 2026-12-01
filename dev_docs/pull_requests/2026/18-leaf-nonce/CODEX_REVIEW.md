# Review of PR #18

The builder passes the script and style nonces separately when it opens a rich-text setting. The LiveView tests exercise the rendered Leaf tags with distinct nonce values and verify the editor settings on a host without nonces. The five dependency entries changed by the PR already match main.

**IMPROVEMENT - MEDIUM** — The source check could accept a missing nonce when a different attribute on the same line called the expected helper. This would let a future editor call site pass the guard with an empty nonce.
