# Scripts

This directory contains standalone utility scripts, one subdirectory per tool or task (`archinstall/`, `cashew_to_coins/`, `folder_to_win_path/`, `imagemagick/`, `obsidian/`). These scripts are independent helpers; they are not part of the `deploy/` setup program and are not applied by GNU Stow.

## Rules

- Keep each script self-contained in its own subdirectory; add a new script as a new subdirectory rather than mixing scripts together.
- Bash scripts start with `#!/usr/bin/env bash` and `set -euo pipefail`, print usage to stderr, and exit with a non-zero status on failure. Follow the pattern in `imagemagick/image-to-png.sh`.
- Include a comment or `README.md` in the script directory when the script needs setup context, installation steps, or a related guide; link to the matching guide under `guide/` with a relative path.
- Scripts that change system state (environment variables, installed packages) must be safe to inspect before running; document what they change.
- Do not hard-code personal paths, credentials, or machine-specific values; take them as arguments or environment variables.