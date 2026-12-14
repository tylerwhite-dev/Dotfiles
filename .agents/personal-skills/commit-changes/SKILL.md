---
name: commit-changes
description: Suggest commit messages or prepare and execute an approved Git commit plan. Use only when explicitly requested for commit work.
---

# Git commit preparation

Skill maintenance is not commit work. Use the user's language for explanations and repository conventions for commit messages.

## Mode and scope

- **Suggestions only:** Inspect the selected changes and return messages. Do not stage or commit.
- **Commit existing changes:** A bare `$commit-changes` means prepare a plan and execute it after approval. Do not edit application code.
- **Edit and commit:** Make the requested edits, then follow this workflow.

Commit work does not independently authorize builds, tests, installation, deployment, or unrelated edits. Ordinary hooks may run within project and session restrictions; disclose a known conflict before committing. Never bypass hooks without explicit authorization.

## Inspect and plan

1. Establish the repository, checkout, HEAD, and selected scope. Read status, complete staged and unstaged diffs, and relevant untracked files. Record unrelated changes; inspect their contents only when needed to separate them. Check nested repositories when their contents or references are involved. Stop on unresolved conflicts. Ask only about material ambiguity that inspection cannot resolve.
2. Follow message conventions in this order: user instructions, repository rules, then recent relevant history. If none exists, use Conventional Commits. Do not invent task references. Keep subjects concise; add a body for a non-obvious reason or constraint. Validate with locally available commitlint when configured and allowed, without installing it.
3. Group independently meaningful and revertible purposes, keeping supporting code and tests together. Honor explicit grouping. For partial-file commits, identify the included hunks and intermediate contents.
4. Internally record enough of the reviewed content and index state to detect changes before execution, including modes, binary content, and submodule references where relevant.
5. Show the repository and ordered commits, each with selected paths or hunks and its complete message in a separate fenced `text` block.

## Approve and wait

Existing explicit approval covers the plan when its contents, grouping, order, and full messages were already agreed. Otherwise request approval after showing the plan, using `request_user_input_async` when available and suitable, or chat. Accept unambiguous approval through either channel.

Until approval, leave the real index and history unchanged. Prompt delivery, `accepted: true`, preselection, and elapsed time are not consent. Use a supported waiting mechanism; if the turn must end, include the complete pending plan in the final response and resume after the reply. No answer leaves the plan pending; a clear refusal or stop cancels execution.

One approval covers the sequence. Changed contents, grouping, order, or message meaning require a revised plan and fresh approval. Meaning-preserving typo corrections and safe retries do not; disclose message corrections and honor requests for exact text.

## Execute and verify

Before each commit, check that the checkout, expected HEAD, index, and selected content still match the reviewed state, accounting for earlier verified commits.

For the ordinary case without unrelated staged changes:

1. Stage only the approved paths or hunks. Do not stage a whole file containing excluded changes.
2. Read the actual staged diff and verify that it contains exactly the approved changes, including relevant modes and non-text entries.
3. Commit using `git commit -F` or separate `-m` arguments to preserve message newlines. Allow hooks to run.
4. Verify the resulting parent, full message, and committed changes, plus any hook effects on the index and working tree, before proceeding.

### Unrelated staged changes or complex splits

Use this branch only when the ordinary procedure cannot exclude and preserve other staged work. Keep temporary indexes and recovery material outside the working tree.

- Record original index entries by path, stage, mode, and object ID. Prepare exact intermediate content for shared files and expected commit trees for complex splits.
- Use a temporary index initialized from the expected HEAD and containing only the approved commit content. Scope `GIT_INDEX_FILE` to the intended commands. Verify the temporary index before committing.
- Before creating the commit, establish how to retain unrelated staged hunks while updating committed entries in the real index. If the composition cannot be verified, explain the specific conflict and stop.
- After verifying the commit, recheck the real index and update only the approved affected entries to the expected state. Never replace it wholesale with the temporary index. Preserve excluded staged and working-tree changes.

## Errors and result

On an error, unexpected change, or hook-modified content, pause writes and inspect HEAD, index, and selected content. A failed command may still have created a commit: verify it before retrying. Read errors are not evidence of absent entries.

Continue under existing approval only when the state is understood and the approved plan remains valid. Otherwise revise the plan and seek approval. Do not automatically fix hook failures, reset the index, or amend commits to recover. After a user stop, resume only on an explicit request.

Finally verify status and preservation of unrelated work. Remove only this run's unnecessary scratch files; retain and identify material needed for recovery after a partial failure.

For suggestions, return the messages. After execution, report verified hashes and subjects, checks performed, remaining planned commits, and unexpected or unverified state. Repeat full message bodies only on request.
