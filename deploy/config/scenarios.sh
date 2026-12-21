#!/usr/bin/env bash

# Platform availability and queue order still come from the procedure catalog.
declare -Ag SETUP_SCENARIO_PROCEDURES=(
  [minimal]='native_packages zsh_default homebrew homebrew_extended dotfiles post_install git_lfs_pull'
  [desktop]='native_packages native_desktop yay zsh_default homebrew homebrew_fonts homebrew_extended flatpak_apps dotfiles post_install git_lfs_pull'
  [wsl]='native_packages yay zsh_default homebrew homebrew_extended dotfiles post_install git_lfs_pull'
  [mac]='macos_command_line_tools macos_metal macos_finder macos_spaces homebrew homebrew_fonts homebrew_extended homebrew_casks dotfiles'
)
