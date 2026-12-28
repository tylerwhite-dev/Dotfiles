#!/usr/bin/env bash

package_group brew shell_tools \
  starship zoxide fzf eza \
  zsh-autosuggestions zsh-syntax-highlighting pfetch-rs fastfetch \
  taproom hf \
  herdr tmux zellij

package_group brew util_tools \
  lazygit lazyjournal mailsy tio \
  yazi superfile zip stow \
  nvtop btop macmon \
  hexyl dust duf fd ripgrep jq \
  typtea typioca \
  rtk-ai/tap/rtk

package_group brew dev_tooling \
  fresh-editor neovim lazydocker \
  nvm rustup uv sdkman-cli go qt bun \
  podman cmake ninja \
  mise hyperfine lazysql

package_group brew media_tools \
  yt-dlp ffmpeg ffmpeg-full imagemagick imagemagick-full \
  aria2 SurgeDM/tap/surge

package_group brew cli_harness \
  opencode hermes-agent pi-coding-agent \
  codex claude-code kimi-code antigravity-cli \
  openclaw cline

package_category brew shell "Shell" shell_tools
package_category brew utils "Utils" util_tools
package_category brew dev_tools "Dev tools" dev_tooling
package_category brew media "Media" media_tools
package_category brew harness "CLI Harness" cli_harness

package_alias brew hf "hugging face"
package_alias brew zsh-autosuggestions "zsh suggestions"
package_alias brew zsh-syntax-highlighting "zsh syntax"
package_alias brew rtk-ai/tap/rtk "rtk"
package_alias brew SurgeDM/tap/surge "surge"

# Supplies defaults when the earlier Zsh procedure was selected, plus the
# larger CLI set for the WSL, desktop and macOS presets. The minimal preset
# omits fzf and eza.
homebrew_extended_package_defaults() {
  local -n __homebrew_defaults_result="$1"
  local zsh_selection
  local mode="${3:-}"
  __homebrew_defaults_result=()
  workflow_selection zsh_selection zsh_default
  if [[ "$zsh_selection" == yes ]]; then
    __homebrew_defaults_result=(
      starship
      zsh-autosuggestions zsh-syntax-highlighting
      pfetch-rs
      herdr zoxide
      stow
    )
    if [[ "$mode" != minimal ]]; then
      __homebrew_defaults_result+=(fzf eza)
    fi
  fi
  if [[ "$mode" == wsl || "$mode" == desktop || "$mode" == mac ]]; then
    __homebrew_defaults_result+=(
      lazygit superfile zip btop jq typioca
      fresh-editor neovim
      opencode
      fastfetch
    )
  fi
}

# Reports which of the given packages Homebrew already has installed.
homebrew_extended_installed_packages() {
  executor_brew_installed "$1" all "${@:2}"
}

# Installs the user-selected extended Homebrew packages.
action_install_homebrew_extended() {
  local platform="$1"
  local package command_path
  local -a selected=() post_command=()

  workflow_selected_packages selected homebrew_extended || return
  if ((${#selected[@]} == 0)); then
    return 0
  fi

  if [[ " ${selected[*]} " == *" sdkman-cli "* ]]; then
    executor_brew tap sdkman/tap || return
    executor_brew trust --tap sdkman/tap || return
  fi
  if [[ " ${selected[*]} " == *" rtk-ai/tap/rtk "* ]]; then
    executor_brew tap rtk-ai/tap || return
  fi
  if [[ " ${selected[*]} " == *" SurgeDM/tap/surge "* ]]; then
    executor_brew tap SurgeDM/tap || return
    executor_brew trust --tap SurgeDM/tap || return
  fi

  HOMEBREW_NO_INSTALL_UPGRADE=1 \
    executor_brew install "${selected[@]}" || return
  for package in "${selected[@]}"; do
    catalog_package_post_install post_command brew "$package"
    ((${#post_command[@]})) || continue
    executor_resolve_command command_path "${post_command[0]}" || return
    executor_run "$command_path" "${post_command[@]:1}" || return
  done
}

procedure_define homebrew_extended
procedure_handler homebrew_extended action_install_homebrew_extended
procedure_platforms homebrew_extended arch debian fedora macos
procedure_requires homebrew_extended homebrew
procedure_selectable homebrew_extended
procedure_installed_probe homebrew_extended homebrew_extended_installed_packages
procedure_defaults_handler homebrew_extended homebrew_extended_package_defaults
procedure_packages homebrew_extended \
  brew shell \
  brew utils \
  brew dev_tools \
  brew harness \
  brew media
message_define procedure.homebrew_extended.question \
  "Select the extended Homebrew packages to install?"
message_define procedure.homebrew_extended.label \
  "Install the extended Homebrew package set"
message_define procedure.homebrew_extended.description \
  "An additional tap will be added when needed. Select the packages to install:"
