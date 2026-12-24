---
name: commit-changes
description: Suggest commit messages or prepare and execute an approved Git commit plan for current-task or explicitly selected changes. Use only when explicitly requested for commit work.
---

# Git commit preparation

Use the user's language for explanations and repository conventions for messages. Skill maintenance is not commit work.

## Resolve scope

- Bare invocation: prepare commits for changes belonging to the current task. Use conversation context and known edits; never assume all dirty files belong to the task. If task ownership cannot be established, ask one focused question.
- Explicit paths, hunks, or `all` override the default scope. `all` includes tracked and relevant untracked changes, subject to safety exclusions. `single` or `split` controls grouping; `staged` explicitly selects staged content. A numeric argument is a task ID, not a path.
- Suggestions only: return messages without staging or committing. Edit and commit: perform only explicitly requested edits, then follow this workflow.
- Ignore existing staging when choosing scope unless explicitly requested; preserve unrelated staged content throughout execution. Inspect staged and unstaged states separately when needed to detect overlapping changes.
- Resolve task ID from explicit arguments, current task context, then unambiguous branch naming. Ask only if conflicting references remain material. Omit unknown IDs. Never read tasks from GitLab or query remote issue trackers.

## Inspect and plan

1. Identify repository, worktree, branch and HEAD; inspect status and diff summaries first. Stop if no selected changes. Ask if the target repository or scope is materially ambiguous. For unusual Git states read `references/edge-cases.md`.
2. Read complete selected staged/unstaged changes and relevant untracked contents, including modes, binaries and submodule references where applicable. Inspect unrelated contents only to separate or preserve them. Do not review the whole project or repeat semantic analysis of unchanged content.
3. Perform the targeted safety and cleanliness check below. Resolve exclusions before approval.
4. Follow message conventions in order: explicit user instructions, repository rules, then at most 15 recent relevant commits (normally 10–15, fewer if sufficient). Otherwise use Conventional Commits. Keep subjects concise; add a body only for meaningful reasons or constraints. Preserve user-supplied exact messages. Never invent task references.
5. Prefer the minimum number of logically complete, independently revertible commits. Keep implementation, supporting tests, documentation and required dependencies together. Split independent purposes or tasks; honor explicit grouping. For partial files identify exact included hunks and intermediate contents.
6. Record reviewed content and index state sufficient for later verification, using object IDs, modes, hashes or expected trees where possible. Show repository, ordered commits, selected paths/hunks, complete messages in separate fenced `text` blocks, and exclusions/warnings. Do not ask about decisions that can safely be proposed in this plan.

## Targeted safety and cleanliness check

Inspect selected changes and new candidate files for secrets, private keys, tokens, build outputs, logs, caches, dumps, temporary files, unexpected binaries/archives, local-only configuration, and newly enabled unsafe developer features (debug/admin panels, auth bypass, disabled certificate/security checks, test overrides, sensitive logging). Distinguish intentional tracked dependencies, generated sources and fixtures from accidental artifacts using repository conventions. Do not flag ordinary debug code solely because it exists; focus on unsafe activation or exposure.

Report suspicious findings before approval with path, line when applicable, reason and consequence; never reproduce secret values. Exclude suspicious files or separable hunks from the proposed plan. Block inclusion of detected secrets. For enabled unsafe developer features, explicitly ask for a decision before including them; if safe separation is impossible, stop and explain. Do not delete files, edit code, or change ignore rules to fix findings without a separate request. This is a targeted check, not code review or a guarantee of security.

## Approve and wait

Request one approval for the entire ordered plan unless its exact contents, grouping, order and full messages were already explicitly approved. Use request_user_input_async when available and suitable, otherwise chat. Leave real index and history unchanged until approval. Prompt delivery, accepted tool calls, preselection and elapsed time are not consent. If waiting requires ending the turn, return the complete pending plan and resume after explicit approval. Refusal or stop cancels execution.

Changed contents, grouping, order or message meaning require revised approval. Meaning-preserving typo corrections and safe retries do not; disclose corrections and honor exact text requests.

## Execute and verify

Do not run builds, tests, linters, installations or deployments without a separate request. Allow ordinary hooks within project/session restrictions; disclose known conflicts before committing. Never bypass hooks without explicit authorization. Do not push, amend, reset, stash, switch branches or pull as part of this workflow.

Before each commit verify checkout, expected HEAD, index and selected content against the reviewed state, accounting for previous verified commits. Use hashes/object IDs where sufficient rather than rereading unchanged diffs semantically.

For ordinary commits without unrelated staged changes:
1. Stage only approved paths or hunks; never stage an entire file containing excluded changes.
2. Verify actual staged content exactly matches approved content, including modes and non-text entries.
3. Commit using `git commit -F` or separate `-m` arguments to preserve newlines. Allow hooks to run.
4. Verify parent, full message, committed tree and hook effects on index and working tree before proceeding.

If unrelated staged changes or complex splits cannot be safely handled by the ordinary procedure, read `references/complex-commits.md` before writing. On errors, unexpected changes, hook modifications or partial failures, read `references/recovery.md` before retrying.

Finally verify status and preservation of unrelated work. Remove only unnecessary scratch files created by this run; retain and identify recovery material. Report verified hashes and subjects, checks performed, exclusions, remaining planned commits and unexpected or unverified state. Repeat full message bodies only on request.
