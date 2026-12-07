# OpenSpec

OpenSpec skills help you agree on a change before implementation and then
incorporate its requirements into the main specifications. Enter a command in
Codex chat and add a task description or change name.

| Command | Purpose |
| --- | --- |
| `$openspec-explore` | Investigates the problem, existing code, and possible solutions. Does not implement the change. |
| `$openspec-propose` | Creates a proposal, design, specification changes, and implementation tasks. |
| `$openspec-update-change` | Updates the documents of an existing change to reflect new decisions. Does not edit code. |
| `$openspec-apply-change` | Implements the tasks in an agreed change. |
| `$openspec-sync-specs` | Incorporates specification changes into the main specifications without archiving. |
| `$openspec-archive-change` | Finalizes and archives a completed change. |

Typical order: **explore → propose → review and agree → apply → archive**.
Use `update-change` when decisions change during review, and `sync-specs` if
the main specifications need to be updated before archiving.

Example workflow:

```text
$openspec-explore Investigate how to add an action after package installation in deploy.
$openspec-propose Prepare a change based on the agreed solution.
$openspec-update-change Update the change to address the review feedback: <describe feedback>.
$openspec-apply-change Implement the agreed change.
$openspec-archive-change Archive the completed change.
```

Review the proposal, design, specifications, and tasks after `propose`. Agree on
the intended behavior before `apply`. Use `update-change` only if the documents
need revision, then review them again. Archive the change after implementation
and verification are complete.

These are Codex skill commands, not OpenSpec CLI terminal commands.
