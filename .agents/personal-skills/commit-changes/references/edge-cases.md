# Unusual Git states

- Unresolved conflicts: stop. Merge, rebase, cherry-pick or revert in progress: stop ordinary workflow and ask for explicit operation-specific instructions.
- Detached HEAD: disclose and require explicit approval of the detached target.
- Unborn branch: use the empty tree as comparison baseline; verify the first commit has no parent. Do not use a HEAD-dependent temporary-index procedure unchanged.
- Missing identity or signing failure: report; do not change Git configuration or disable signing. Respect configured signing.
- Nested repositories and submodules: distinguish internal changes from parent gitlink updates. Do not commit across repositories without explicit scope; order dependent commits appropriately.
- Remote divergence: do not fetch, pull, rebase or push to resolve it as part of commit preparation.
- Large diffs: inspect selected content in chunks, not unrelated project files. If complete review is infeasible, disclose the gap and stop rather than approve unseen changes.
