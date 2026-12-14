---
name: agent-kit
description: Install or update this Dotfiles repository's personal skills in the current harness and register the three mandatory startup skills in its global instructions.
---

# Agent kit

Resolve the source directory from the actual location of this `SKILL.md`: its parent is `agent-kit`, and the next parent is the personal skills directory. Resolve symlinks first; do not assume the current working directory, repository location, operating system, or user home path. Verify that the source contains the three startup skills.

Install the task skills from this source. Keep `agent-core`, `agent-tools`, and `agent-workflow` as startup-only instructions read from their source files through the harness's global instructions; do not install them as discoverable skills. Exclude `agent-kit` itself from installation. Use the user's language for explanations. A request to create or edit this skill does not execute the installation.

## Locate the targets

Identify the current harness and its configured user-level skill directory and automatically loaded global instruction file. Honor custom configuration paths. Use local configuration or current official documentation when the locations or loading behavior are uncertain; ask only if the intended harness remains ambiguous.

Use the global scope so the rules apply across repositories. Do not edit the current project's `AGENTS.md` for this purpose. Check for an active instruction override that would hide the file being edited.

## Install the skills

Enumerate immediate source directories containing `SKILL.md`, excluding `agent-kit`, `agent-core`, `agent-tools`, and `agent-workflow`. Install each complete directory, including supporting resources, into the harness's user skill directory. Preserve names and relative paths so inter-skill references still work.

Create missing installations. If a skill with the same name is already available in the harness, ask the user whether to replace it with the Dotfiles version or keep the installed version. Identify the existing location and any differences; choices for multiple skills may be collected together. Wait for an explicit choice before replacing an existing skill. Keeping it means leaving its files unchanged. Identical versions require no file changes. If the harness does not support replacing a bundled skill, report the limitation instead of bypassing it.

Preserve unrelated installed skills and never copy a directory onto itself or modify the source through a destination symlink.

If any of the three startup-only skills were installed previously, identify their registered copies or links. When removal from discovery is authorized, move only the verified Dotfiles installations to a backup location outside every skill discovery directory, preserving the repository sources. Otherwise ask whether to migrate them; if declined, report that they remain discoverable. Do not remove unrelated same-name skills or rely on harness-specific invocation metadata to hide them.

## Register mandatory startup reading

Create or update one marked block in the harness's global `AGENTS.md`, preserving all existing instructions outside it. Use the block below, replacing `<personal-skills>` with the verified absolute source directory in the current environment; never write the placeholder literally. If an equivalent unmarked instruction already exists, consolidate it without duplicating or removing unrelated rules.

```markdown
<!-- tyler's agent setup:start -->
## Mandatory startup skills

At the start of every new chat, before responding or taking task actions, read the following files in full and apply their instructions throughout the chat. Their names and descriptions alone are not sufficient.

- `<personal-skills>/agent-core/SKILL.md`
- `<personal-skills>/agent-tools/SKILL.md`
- `<personal-skills>/agent-workflow/SKILL.md`

If a required file cannot be read, report the missing source; do not claim it was loaded.
<!-- tyler's agent setup:end -->
```

These references intentionally point to the Dotfiles sources, not installed copies. Generate paths using the current platform's path conventions and verify that all three files are accessible in the harness's execution environment. After moving the checkout or changing systems, rerun this installer to refresh the registered paths. Do not invent a mapping to a remote filesystem.

If the harness loads a differently named global instruction file, connect this `AGENTS.md` through its supported import mechanism, or place the same block in the actual loaded file when imports are unavailable. Account for active overrides. Do not assume a Markdown link imports file contents. This setup instructs the model to read the skills; it does not inject their full text automatically.

## Verify and report

Verify that newly installed and user-approved replacement task skills and their resources match the source, and that skills the user chose to keep remain unchanged. Confirm that the active global instructions contain exactly one startup block, the three source files remain accessible, and no migrated startup-only copies remain in the harness's discovery directories. Report any remaining discovery conflicts and backup locations. Report installed, updated, unchanged, and blocked skills, the destination directory, and the instruction file or import used. Mention any required harness reload or new session based on its actual behavior. Do not claim a future chat loaded the skills unless a new-session check was actually performed.
