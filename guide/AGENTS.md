# Guides

This directory is the personal knowledge base of the repository: Markdown how-to guides for tools, platforms, and workflows. It is documentation only; nothing here is applied by GNU Stow or the `deploy/` setup program.

## Layout

- Top-level topic files (`docker.md`, `tio.md`, `toolchains.md`) cover cross-platform subjects.
- Subdirectories group guides by platform (`linux/`, `macos/`, `windows/`) or tool (`git/`, `yt-dlp/`, `imagemagic/`).
- A directory's landing document is `README.md`, always capitalized, with at most one per directory. It links to the guides in that directory and to related guides elsewhere.
- Other documents are lowercase, one word where possible, no spaces.

## Rules

- Write guides in English, matching the existing documents.
- Prefer short, command-focused sections with fenced code blocks labeled by language (`bash`, `powershell`, ...).
- Cross-reference related guides and scripts with relative Markdown links; keep those links current when files move or are renamed.
- Guides describe manual procedures; the automated installation flow lives in `deploy/`. Do not duplicate deployment logic here, but do link to it when a guide overlaps with an automated procedure.