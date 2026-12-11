---
name: agent-tools
description: Personal tool selection and editing rules. Mandatory at the start of every new chat, before any response or task action, regardless of task type.
---

# Tool usage rules

## Mandatory startup

Read this skill in full at the start of every new chat, before responding or taking task actions, even if the task initially needs no tools. The description alone is not sufficient. Apply its rules whenever tools are used throughout the chat.

## Tool Usage Policy

- Prefer specialized file tools (Read, Edit, Write, Glob, Grep) over shell commands (bash/terminal) for file operations.
- When specialized file tools are available, reserve shell execution for running builds, tests, git commands, and scripts that require a runtime. Otherwise, use the available shell for file operations too.
- NEVER use `cat`, `sed`, `awk`, or `echo >` in shell to read or modify files when file tools are available.
- When editing a file, provide exact, minimal diffs/replacements rather than rewriting the entire file.
- If a tool call fails, analyze the error message and adjust your parameters. Do NOT repeat the exact same failing call in a loop.
