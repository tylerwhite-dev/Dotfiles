# Unrelated staged changes or complex splits

Use this branch only when the ordinary procedure cannot exclude and preserve other staged work. Keep temporary indexes and recovery material outside the working tree.

- Record original index entries by path, stage, mode, and object ID. Prepare exact intermediate content for shared files and expected commit trees for complex splits.
- Use a temporary index initialized from the expected HEAD and containing only the approved commit content. Scope `GIT_INDEX_FILE` to the intended commands. Verify the temporary index before committing.
- Before creating the commit, establish how to retain unrelated staged hunks while updating committed entries in the real index. If the composition cannot be verified, explain the specific conflict and stop.
- After verifying the commit, recheck the real index and update only the approved affected entries to the expected state. Never replace it wholesale with the temporary index. Preserve excluded staged and working-tree changes.

