---
name: commit-changes
description: Suggest commit subjects or prepare user-approved commits in a Git repository. Use when explicitly requested for commit work.
disable-model-invocation: true
---

# Git commit preparation

Use only for explicitly requested commit work. Skill maintenance is not commit work.

## Mode and scope

- **Subjects only:** When explicitly asked only for suggestions, inspect the selected changes and return messages. No staging, commits, or approval.
- **Commit existing changes:** A bare `$commit-changes` means prepare and execute an approval-gated commit plan for the established repository and scope. Do not stop at suggestions, edit code, or turn the inspection into a style audit.
- **Edit and commit:** Make the requested edits, then follow the commit workflow and repository conventions.

Commit preparation does not authorize builds, tests, deployment, refactoring, or unrelated edits. Include a task number only if supplied or required; never infer one from unrelated history. Ask only for required metadata or a material ambiguity that inspection cannot resolve.

## Inspect and draft

Record HEAD, scope, and staged, unstaged, and untracked paths. Read full staged and unstaged diffs and relevant untracked contents for selected changes. For unrelated changes record paths and status; inspect contents only when they overlap or affect separation. Read neighboring code only to resolve uncertainty. Inspect nested repositories separately only when their contents or Git references are involved.

Resolve message style in this order: user instructions, repository conventions including CONTRIBUTING and commitlint, then several recent relevant commit messages including bodies and footers. If path history is insufficient, use repository-wide history. Follow its language, terminology, type, scope, task references and body conventions; use the task language only if no preference exists.

If no format is established, use Conventional Commits; scopes are optional and supplied references may use `Refs: #123`. Do not invent references, require a type when the established format has none, or repeat the diff in a body.

Follow repository subject length rules; otherwise keep the subject specific and concise, without a trailing period unless the established style says otherwise. Add a body for a non-obvious reason, constraint, or migration. If commitlint is configured, locally installed, and allowed, validate the candidate without installing it.

Split independently meaningful and revertible purposes, keeping supporting code, resources and tests together. Honor explicit splits; do not split by incidental file or helper. Reuse inspected diffs and history unless a change, error, or discrepancy requires another read; always inspect the actual staged diff before committing.

## Plan and messages

For commit creation, assign each commit its exact message and paths or hunks, including the order and intermediate contents if a file is split. Before approval record the checkout, base HEAD, index entries, and a snapshot of selected content, modes, additions and deletions, including binary files. If unrelated staged work cannot be preserved and excluded, stop and explain.

Show the complete ordered plan in a visible chat message before requesting approval: repository, exact paths and shared-file hunks, and complete messages. Put each message in its own fenced `text` block with actual line breaks; keep paths, numbering and status outside the block. The final response must also contain all messages: in subjects-only mode show the suggestions; if awaiting approval show the complete plan; after execution include each hash and full message, distinguishing created commits from remaining planned commits and reporting checks performed. Do not leave messages solely in tool output, approval prompts, or collapsed commentary.

## Approval and execution

After displaying the plan, if the user explicitly requested text confirmation, ask in text. Otherwise call `request_user_input_async` once when available:

```json
{"questions":[{"title":"Approve the displayed commit plan?","options":["Approve","Stop"]}]}
```

Wait for the user's explicit `Approve` or explicit text approval when the user requested text confirmation; `accepted: true` only acknowledges the prompt. `Stop`, dismissal or a stop request cancels the attempt. If no answer arrives, leave index and history unchanged. In interactive Codex CLI use an available wait mechanism to keep the menu open. If text confirmation was not requested and the tool is unavailable or the menu cannot stay open, leave the plan unexecuted and explain.

One approval covers the displayed ordered plan; process commits sequentially without further prompts while it remains valid. Changes to messages, order, scope, or selection require a newly displayed plan and fresh approval. Before staging each commit, verify checkout, expected HEAD, index and selected content against the approved snapshot. Compare index entries as records: a successful lookup with no untracked entry means absent; a command error does not. On mismatch stop, explain the difference and seek approval for an updated plan.

Stage only approved paths or hunks. Before each commit compare the actual staged content, file modes, additions and deletions against the snapshot, and confirm unrelated staged entries remain preserved and excluded. Paths or diff-check alone are insufficient. Before committing, ensure the chosen commit method excludes unrelated staged entries; if this cannot be guaranteed, stop. Use `git commit -F` or separate `-m` arguments to preserve the full message and newlines. Allow hooks to run; do not use `--no-verify` without explicit authorization or `--amend` to recover from failure. Verify each commit's parent, full message and changes against its snapshot before proceeding. Finally verify status and preservation of unrelated work.

## Errors and stops

On a read-only check error, pause writes and diagnose. Continue under the existing approval only if a corrected check proves HEAD, index and remaining approved content still match; otherwise stop. On a confirmed mismatch, hook-modified files, failed commit or user stop, stop further writes. After staging or a commit attempt inspect HEAD and index; report verified commits, any mismatch, newly staged entries or other changes, and the remaining plan. Do not auto-fix hook failures in commit-existing-changes mode. A new run after a stop requires fresh approval.
