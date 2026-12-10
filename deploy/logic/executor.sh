#!/usr/bin/env bash

# Prints and executes a command.
executor_run() {
  ui_command "$@"
  "$@"
}

# Checks that a required command exists.
executor_require() {
  local command="$1"

  if command -v "$command" >/dev/null 2>&1; then
    return 0
  fi

  error_report error.command_missing "$command"
  return 1
}

# Resolves a command from PATH or the configured Homebrew bin directory.
executor_resolve_command() {
  local -n result_ref="$1"
  local command_name="$2"
  local brew_bin
  local brew_command

  if command -v "$command_name" >/dev/null 2>&1; then
    result_ref="$command_name"
    return 0
  fi

  brew_bin="$(executor_brew_bin)" || return
  brew_command="${brew_bin%/*}/${command_name}"
  if [[ -x "$brew_command" ]]; then
    result_ref="$brew_command"
    return 0
  fi

  error_report error.command_missing "$command_name"
  return 1
}

# Builds a command prefixed with sudo when the current user is not root.
_executor_root_command() {
  local -n result_ref="$1"
  shift

  if ((EUID == 0)); then
    result_ref=("$@")
  else
    executor_require sudo || return
    result_ref=(sudo "$@")
  fi
}

# Runs a command with the privilege prefix selected by _executor_root_command.
executor_run_as_root() {
  local -a command=()
  _executor_root_command command "$@" || return
  executor_run "${command[@]}"
}

# Retries a command after failures, reporting each retry to the user.
executor_retry() {
  local attempts="$1"
  local delay_seconds="$2"
  shift 2

  local attempt
  local retry_message

  for ((attempt = 1; attempt <= attempts; attempt++)); do
    if executor_run "$@"; then
      return 0
    fi

    if ((attempt < attempts)); then
      message_format retry_message status.retry \
        "$delay_seconds" "$attempt" "$attempts"
      ui_notice "$retry_message"
      sleep "$delay_seconds"
    fi
  done

  return 1
}

# Combines root command construction with executor_retry.
executor_retry_as_root() {
  local attempts="$1"
  local delay_seconds="$2"
  shift 2

  local -a command=()
  _executor_root_command command "$@" || return
  executor_retry "$attempts" "$delay_seconds" "${command[@]}"
}

# Refreshes the sudo timestamp when a later action needs root access.
executor_prepare_privilege() {
  if ((EUID == 0)); then
    return 0
  fi

  executor_require sudo || return
  sudo -v
}

# Downloads a URL through curl using the command execution seam.
executor_download() {
  local url="$1"
  local destination="$2"

  executor_require curl || return
  executor_run curl \
    --fail \
    --location \
    --connect-timeout 20 \
    --retry 3 \
    --retry-all-errors \
    --retry-delay 5 \
    --output "$destination" \
    "$url"
}

# Creates a unique temporary file for command execution.
executor_temp_file() {
  mktemp "${TMPDIR:-/tmp}/dotfiles-setup.XXXXXX"
}

# Checks the selected Apple toolchain without changing the active directory.
executor_macos_developer_tools_ready() {
  xcode-select -p >/dev/null 2>&1 && xcrun clang --version >/dev/null 2>&1
}

# Restarts only the current user's running Finder or Dock process.
executor_restart_macos_app() {
  local app="$1"
  case "$app" in Finder|Dock) ;; *) return 2 ;; esac
  executor_require pgrep || return
  executor_require killall || return
  if pgrep -u "$(id -u)" -x "$app" >/dev/null; then
    executor_run killall -u "$(id -un)" "$app" || return
  fi
  return 0
}

# Returns the Homebrew binary path for the current platform.
executor_brew_bin() {
  case "${OSTYPE:-}" in
    darwin*)
      if [[ -x /opt/homebrew/bin/brew ]]; then
        printf '%s\n' /opt/homebrew/bin/brew
      elif [[ -x /usr/local/bin/brew ]]; then
        printf '%s\n' /usr/local/bin/brew
      elif [[ "$(uname -m)" == "arm64" ]]; then
        printf '%s\n' /opt/homebrew/bin/brew
      else
        printf '%s\n' /usr/local/bin/brew
      fi
      ;;
    *)
      printf '%s\n' "$SETUP_BREW_BIN"
      ;;
  esac
}

# Runs a Homebrew command with stable no-prompt and retry settings.
executor_brew() {
  local brew_bin
  brew_bin="$(executor_brew_bin)"

  executor_retry "$SETUP_RETRY_ATTEMPTS" "$SETUP_RETRY_DELAY_SECONDS" env \
    HOMEBREW_NO_ANALYTICS=1 \
    HOMEBREW_NO_ASK=1 \
    HOMEBREW_NO_AUTO_UPDATE=1 \
    HOMEBREW_CURL_RETRIES=3 \
    "$brew_bin" "$@"
}

# Prints the installed Homebrew formulae or casks, one name per line.
# Missing Homebrew is a successful empty list; command failures propagate.
_executor_brew_list() {
  local kind="$1"
  local brew_bin

  brew_bin="$(executor_brew_bin)" || return
  [[ -x "$brew_bin" ]] || return 0
  env \
    HOMEBREW_NO_ANALYTICS=1 \
    HOMEBREW_NO_ASK=1 \
    HOMEBREW_NO_AUTO_UPDATE=1 \
    "$brew_bin" list "--$kind"
}

# Collects installed candidates from formulae, casks, or both (all).
executor_brew_installed() {
  local -n __executor_installed_result="$1"
  local __executor_installed_kind="$2"
  shift 2

  local __executor_installed_name __executor_installed_package __executor_installed_output
  local __executor_installed_list_kind
  local -a __executor_installed_kinds=("$__executor_installed_kind")
  local -A __executor_installed_set=()

  __executor_installed_result=()
  if [[ "$__executor_installed_kind" == all ]]; then
    __executor_installed_kinds=(formula cask)
  fi
  for __executor_installed_list_kind in "${__executor_installed_kinds[@]}"; do
    __executor_installed_output="$(_executor_brew_list "$__executor_installed_list_kind")" || return
    while IFS= read -r __executor_installed_name; do
      [[ -n "$__executor_installed_name" ]] || continue
      __executor_installed_set["$__executor_installed_name"]=1
    done <<< "$__executor_installed_output"
  done
  for __executor_installed_package in "$@"; do
    if [[ -v "__executor_installed_set[$__executor_installed_package]" ]]; then
      __executor_installed_result+=("$__executor_installed_package")
    elif [[ "$__executor_installed_package" == */* &&
      -v "__executor_installed_set[${__executor_installed_package##*/}]" ]]; then
      __executor_installed_result+=("$__executor_installed_package")
    fi
  done
  return 0
}

# Shared native installer for the base set and approved requirements.
executor_install_native_items() {
  local platform="$1" kind="$2"
  shift 2
  case "$platform:$kind" in
    arch:package)
      executor_require pacman || return
      executor_retry_as_root "$SETUP_RETRY_ATTEMPTS" "$SETUP_RETRY_DELAY_SECONDS" \
        pacman -Syu --needed --noconfirm "$@" ;;
    debian:package)
      executor_require apt || return
      executor_retry_as_root "$SETUP_RETRY_ATTEMPTS" "$SETUP_RETRY_DELAY_SECONDS" \
        apt update || return
      executor_retry_as_root "$SETUP_RETRY_ATTEMPTS" "$SETUP_RETRY_DELAY_SECONDS" \
        apt install -y "$@" ;;
    fedora:package|fedora:group)
      executor_require dnf || return
      executor_run_as_root dnf config-manager setopt fedora-cisco-openh264.enabled=0 || return
      executor_retry_as_root "$SETUP_RETRY_ATTEMPTS" "$SETUP_RETRY_DELAY_SECONDS" \
        dnf --setopt=timeout=10 makecache --refresh || return
      if [[ "$kind" == group ]]; then
        executor_retry_as_root "$SETUP_RETRY_ATTEMPTS" "$SETUP_RETRY_DELAY_SECONDS" \
          dnf group install -y "$@"
      else
        executor_retry_as_root "$SETUP_RETRY_ATTEMPTS" "$SETUP_RETRY_DELAY_SECONDS" \
          dnf install -y "$@"
      fi ;;
    *) error_report error.native_packages_unsupported "$platform:$kind"; return 1 ;;
  esac
}
