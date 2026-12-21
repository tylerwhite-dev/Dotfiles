#!/usr/bin/env bash
set -Eeuo pipefail
script_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "${script_root}/logic/load.sh"

[[ "$(WSL_DISTRO_NAME=Debian environment_is_wsl; printf '%s' "$?")" == 0 ]]
WSL_DISTRO_NAME='' WSL_INTEROP=/fixture/interop environment_is_wsl

# Isolate OS probes from the host and verify the application's two outputs.
(
  sw_vers() {
    case "$1" in
      -productName) printf 'Fixture OS\n' ;;
      -productVersion) printf '15.2\n' ;;
      *) return 1 ;;
    esac
  }
  OSTYPE=darwin24 environment_detect distribution_family distribution_name
  [[ $distribution_family == macos && $distribution_name == 'Fixture OS 15.2' ]]
  sw_vers() { return 1; }
  if ! OSTYPE=darwin24 environment_detect distribution_family distribution_name; then exit 1; fi
  [[ $distribution_family == macos && $distribution_name == macOS ]]

  _environment_detect_linux() {
    printf -v "$1" '%s' fedora
    printf -v "$2" '%s' 'Fixture Linux'
    return "$probe_status"
  }
  probe_status=0
  OSTYPE=linux-gnu environment_detect distribution_family distribution_name
  [[ $distribution_family == fedora && $distribution_name == 'Fixture Linux' ]]
  probe_status=1
  for system in linux-gnu unsupported; do
    distribution_family=old distribution_name=unchanged
    if OSTYPE="$system" environment_detect distribution_family distribution_name; then exit 1; fi
    [[ $distribution_family == old && $distribution_name == unchanged ]]
  done
)

environment_is_wsl() { [[ "$test_wsl" == 1 ]]; }
for platform in arch debian fedora macos; do
  for test_wsl in 0 1; do
    for mode in minimal desktop wsl mac standard optionals unknown; do
      expected=1
      case "$mode:$platform:$test_wsl" in
        standard:*|optionals:*) expected=0 ;;
        mac:macos:*) expected=0 ;;
        wsl:arch:1|wsl:debian:1|wsl:fedora:1) expected=0 ;;
        minimal:arch:0|minimal:debian:0|minimal:fedora:0|minimal:arch:1|minimal:debian:1|minimal:fedora:1|desktop:arch:0|desktop:debian:0|desktop:fedora:0|desktop:arch:1|desktop:debian:1|desktop:fedora:1) expected=0 ;;
      esac
      actual=0
      environment_scenario_matches "$mode" "$platform" || actual=$?
      [[ "$actual" == "$expected" ]]
    done
  done
done

# Collection performs no installations or yes/no prompts for mandatory steps.
ui_stage() { :; }
ui_select() { printf 'Unexpected yes/no prompt\n' >&2; return 1; }
workflow_installed_packages() { local -n result="$1"; result=(); }
ui_multiselect_grouped() {
  local -n result="$1" initial="$6"
  asked+=("$2")
  if [[ "$2" == *extended* ]]; then
    if [[ "$SETUP_MODE" == mac ]]; then
      [[ "${#initial[@]}" == 10 ]] || return 1
      for package in lazygit superfile zip btop jq typioca \
        fresh-editor neovim opencode pi-coding-agent; do
        [[ " ${initial[*]} " == *" $package "* ]] || return 1
      done
    else
      for package in starship zoxide stow; do
        [[ " ${initial[*]} " == *" $package "* ]] || return 1
      done
      if [[ "$SETUP_MODE" == minimal ]]; then
        for package in fzf eza lazygit superfile zip btop jq typioca \
          fresh-editor neovim opencode pi-coding-agent; do
          [[ " ${initial[*]} " != *" $package "* ]] || return 1
        done
      else
        for package in fzf eza lazygit superfile zip btop jq typioca \
          fresh-editor neovim opencode pi-coding-agent; do
          [[ " ${initial[*]} " == *" $package "* ]] || return 1
        done
      fi
    fi
  fi
  result=()
}
for SETUP_MODE in minimal desktop wsl mac; do
  for platform in arch debian fedora macos; do
    [[ "$SETUP_MODE" != mac || "$platform" == macos ]] || continue
    [[ "$SETUP_MODE" == mac || "$platform" != macos ]] || continue
    asked=()
    questionnaire_collect "$platform" "$platform"
    workflow_selected selected "$platform"
    case "$SETUP_MODE" in
      minimal) expected='native_packages zsh_default homebrew dotfiles post_install git_lfs_pull'; count=1 ;;
      desktop) expected='native_packages zsh_default homebrew dotfiles post_install git_lfs_pull'; count=3 ;;
      wsl) expected='native_packages zsh_default homebrew dotfiles post_install git_lfs_pull'; count=1 ;;
      mac) expected='macos_command_line_tools macos_metal macos_finder macos_spaces homebrew dotfiles'; count=3 ;;
    esac
    if [[ "$platform" == arch && "$SETUP_MODE" != minimal ]]; then
      expected="${expected/native_packages /native_packages yay }"
    fi
    if [[ "$SETUP_MODE" == desktop ]]; then
      ((count += 1))
    fi
    [[ "${selected[*]}" == "$expected" ]]
    [[ "${#asked[@]}" == "$count" ]]
    # Restart must restore every mandatory selection and clear old choices.
    workflow_select native_packages no
    workflow_select_packages homebrew_extended tmux
    questionnaire_collect "$platform" "$platform"
    workflow_selected selected "$platform"
    [[ "${selected[*]}" == "$expected" ]]
    workflow_selected_packages packages homebrew_extended
    [[ "${#packages[@]}" == 0 ]]
  done
done

# Optional choices survive collection and reach the runner's selection.
SETUP_MODE=desktop
ui_multiselect_grouped() {
  local -n result="$1" rows_ref="$4" kinds_ref="$5"
  local index
  result=()
  for index in "${!rows_ref[@]}"; do
    if [[ "${kinds_ref[$index]}" == i ]]; then
      result=("${rows_ref[$index]}")
      break
    fi
  done
}
questionnaire_collect fedora Fedora
workflow_selected selected fedora
[[ "${selected[*]}" == 'native_packages native_desktop zsh_default homebrew homebrew_fonts homebrew_extended flatpak_apps dotfiles post_install git_lfs_pull' ]]
for procedure in native_desktop homebrew_fonts homebrew_extended flatpak_apps; do
  workflow_selected_packages packages "$procedure"
  [[ "${#packages[@]}" == 1 ]]
done

# Base defaults depend on zsh selection; missing/no answers keep installed presets only.
SETUP_MODE=standard
for zsh_answer in yes no unset; do
  workflow_reset
  if [[ "$zsh_answer" != unset ]]; then
    workflow_select zsh_default "$zsh_answer"
  fi
  workflow_installed_packages() { local -n result="$1"; result=(herdr starship); }
  ui_multiselect_grouped() {
    local -n result="$1" initial="$6"
    local -a defaults=(starship zsh-autosuggestions zsh-syntax-highlighting pfetch-rs herdr zoxide fzf eza stow)
    if [[ "$zsh_answer" == yes ]]; then
      [[ "${#initial[@]}" == "${#defaults[@]}" ]] || return 1
      for package in "${defaults[@]}"; do
        [[ " ${initial[*]} " == *" $package "* ]] || return 1
      done
    else
      [[ "${initial[*]}" == 'herdr starship' ]] || return 1
    fi
    # Users can change the list regardless of its defaults.
    result=(stow tmux)
  }
  _questionnaire_read_selectable_packages homebrew_extended fedora 1 1
  workflow_selected_packages packages homebrew_extended
  [[ "${packages[*]}" == 'stow tmux' ]]
done

# --add-optionals resets zsh selection and must not preselect the base set.
SETUP_MODE=optionals
workflow_installed_packages() { local -n result="$1"; result=(); }
ui_multiselect_grouped() {
  local -n result="$1" initial="$6"
  [[ "${#initial[@]}" == 0 ]] || return 1
  result=()
}
workflow_select zsh_default yes
questionnaire_collect_optionals fedora Fedora
workflow_selected_packages packages homebrew_extended
[[ "${#packages[@]}" == 0 ]]
workflow_selection selection zsh_default
[[ "$selection" == no ]]
printf 'Scenario validation passed.\n'
