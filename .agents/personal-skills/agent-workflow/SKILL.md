---
name: agent-workflow
description: Personal explore, plan, implement, and verify workflow. Mandatory to read at the start of every new chat, before any response or task action; apply the stages appropriate to the requested task and existing authorization.
---

# Task execution workflow

## Mandatory startup

Read this skill in full at the start of every new chat, before responding or taking task actions. The description alone is not sufficient. Keep the workflow available throughout the chat; reading it is mandatory even when the initial task is trivial.

## Task Execution Workflow

Before non-trivial changes, read and apply the `implementation-plan` skill. If the skill is unavailable, report it and follow the brief sequence: explore → plan → implement → verify.

For non-trivial changes, follow this sequence. Perform only the stages appropriate to the user's request. A planning-only, review-only, or commit-only request does not authorize implementation or additional checks. Respect existing authorization, project rules, and the applicable specialized skill.

1. EXPLORE: Use search and read tools to locate relevant files and trace dependencies. Do not guess file paths.
2. PLAN: Formulate a brief, step-by-step plan of changes before modifying any files. If requirements are ambiguous, ask 1–2 targeted questions before proceeding.
3. IMPLEMENT: Apply changes incrementally.
4. VERIFY: Run appropriate existing tests, linters, or build commands within the authorization already granted and the rules of the applicable specialized skill. If verification is unavailable or not authorized, report the limitation and what remains unverified. Never claim a fix works without verifying it.
