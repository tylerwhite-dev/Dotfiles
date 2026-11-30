#!/usr/bin/env bash

message_define error.repository_marker_missing \
  "Repository marker not found: %s"

# Applies the repository's Stow packages after checking its marker file.
action_apply_dotfiles() {
  local platform="$1"
  local repository_dir="$2"
  local -a packages=()
  local package
  local stow_command

  if [[ "$platform" == "macos" ]]; then
    packages=(zsh_common wallpaper zsh_mac)
  else
    packages=(zsh_common wallpaper zsh_linux)
  fi

  if [[ ! -f "${repository_dir}/.stow-local-ignore" ]]; then
    error_report error.repository_marker_missing \
      "${repository_dir}/.stow-local-ignore"
    return 1
  fi

  if [[ "${3:-}" == direct ]]; then
    stow_command=stow
  else
    executor_resolve_command stow_command stow || return
  fi

  (
    cd -- "$repository_dir" || return
    executor_run "$stow_command" --no-folding --override='.*' --adopt \
      --dir=. --target="$HOME" . || return
    for package in "${packages[@]}"; do
      executor_run "$stow_command" --no-folding --override='.*' --adopt --target="$HOME" "$package" || return
    done
  )
}

procedure_define dotfiles
procedure_handler dotfiles action_apply_dotfiles
procedure_platforms dotfiles arch debian fedora macos
message_define procedure.dotfiles.question \
  "Apply dotfiles, Zsh configuration, and wallpapers with GNU Stow?"
message_define procedure.dotfiles.label \
  "Apply dotfiles, Zsh config and wallpapers"
message_define procedure.dotfiles.description \
  "Stow will apply .configs, zsh_common, wallpaper, and the platform-specific zsh configuration from the Dotfiles directory."
