#!/usr/bin/env bash

message_define error.current_user_unknown \
  "Could not determine the current user."

message_define error.zsh_missing \
  "Zsh is not installed at /bin/zsh."

# Resolves an existing account without changing its login shell.
_zsh_default_current_user() {
  local resolved_user="${SUDO_USER:-${USER:-}}"
  if [[ -z "$resolved_user" ]]; then
    resolved_user="$(id -un 2>/dev/null)" || resolved_user=""
  fi
  if [[ -z "$resolved_user" ]] || ! id -u "$resolved_user" >/dev/null 2>&1; then
    error_report error.current_user_unknown
    return 1
  fi
  printf -v "$1" '%s' "$resolved_user"
}

# Checks the exact executable used as the login shell.
_zsh_default_shell_available() {
  [[ -x /bin/zsh ]]
}

# Reads an account's login shell from the system account database.
_zsh_default_login_shell() {
  local result_name="$1"
  local account="$2"
  local entry

  entry="$(getent passwd "$account")" || return 1
  [[ -n "$entry" ]] || return 1
  printf -v "$result_name" '%s' "${entry##*:}"
}

# Reports whether an account already logs in with /bin/zsh.
_zsh_default_user_uses_zsh() {
  local login_shell
  _zsh_default_login_shell login_shell "$1" || return 1
  [[ "$login_shell" == /bin/zsh ]]
}

# Reports whether the resolved account needs no login-shell change or root.
_zsh_default_ready() {
  local current_user
  _zsh_default_current_user current_user || return 1
  _zsh_default_user_uses_zsh "$current_user"
}

# Changes the current user's login shell to /bin/zsh with root privileges.
action_set_zsh_default() {
  local current_user
  _zsh_default_current_user current_user || return

  if _zsh_default_user_uses_zsh "$current_user"; then
    if _zsh_default_shell_available; then
      return 0
    fi
  else
    executor_require chsh || return
  fi

  if ! _zsh_default_shell_available; then
    error_report error.zsh_missing
    return 1
  fi

  executor_run_as_root chsh -s /bin/zsh "$current_user"
}

procedure_define zsh_default
procedure_handler zsh_default action_set_zsh_default
procedure_platforms zsh_default arch debian fedora
procedure_requires_root zsh_default arch debian fedora
procedure_ready_probe zsh_default _zsh_default_ready
message_define procedure.zsh_default.question "Set zsh as the default shell?"
message_define procedure.zsh_default.label "Set zsh as the default shell"
message_define procedure.zsh_default.description \
  "The current user's login shell will be changed to /bin/zsh."
