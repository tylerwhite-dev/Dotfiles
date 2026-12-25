# Stow source tree

This directory is the source tree for GNU Stow. It mirrors the home directory: every path here corresponds to the same relative path under `$HOME`, and Stow replaces those home paths with symlinks into this repository. Editing a file here changes the live configuration after Stow is applied; deleting or moving a file here removes the corresponding home entry.

## Packages

Stow applies this directory as separate packages:

- `configs/` itself is the common package. It mirrors the home directory (`.config/`, `.pi/`, `Pictures/`, `.common.zshrc`) and is applied from the repository root:

  ```bash
  stow --no-folding --override='.*' --adopt --dir="$PWD" --target="$HOME" configs
  ```

- `configs/zsh_linux/` and `configs/zsh_mac/` are platform-specific Zsh packages, each containing a `.zshrc`. They are applied separately by `action_apply_dotfiles` in `deploy/config/features/dotfiles.sh`, which picks the package by platform:

  ```bash
  stow --no-folding --override='.*' --adopt --dir="$PWD/configs" --target="$HOME" zsh_linux
  ```

The common package's `.stow-local-ignore` excludes the nested Zsh packages, `.DS_Store`, and vendored `README.md` files from the common Stow run, so those packages are applied only through their own invocations.

## Rules

- Add a new dotfile here at the path that mirrors its location in `$HOME` (for example `configs/.config/nvim/init.lua` becomes `~/.config/nvim/init.lua`). Stow then links it automatically on the next apply.
- Keep the home-relative layout intact; do not introduce nesting that does not exist in `$HOME`.
- Vendored upstream content keeps its own filenames and is never renamed. That currently covers the READMEs under `configs/.config/yazi/`.
- The repository is on a case-insensitive filesystem (`core.ignorecase=true`). Change a filename's case only with `git mv`; a plain rename leaves `git status` empty and the old casing in the index.
- Changes made through Stow are symlinks into this tree, so treat edits here as edits to the live system configuration.