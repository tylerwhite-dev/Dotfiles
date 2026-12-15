#!/usr/bin/env bash

# One widget at a time owns the alternate screen and cleanup traps.
_ui_screen_open() {
  [[ "${__ui_screen_active:-0}" == 0 ]] || return 2
  __ui_old_exit="$(trap -p EXIT)"
  __ui_old_int="$(trap -p INT)"
  __ui_old_term="$(trap -p TERM)"
  __ui_screen_active=1
  printf '\033[?1049h\033[?25l\033[H\033[2J'
  trap '_ui_screen_exit' EXIT
  trap '_ui_screen_abort 130' INT
  trap '_ui_screen_abort 143' TERM
}

_ui_screen_close() {
  if [[ "${__ui_screen_active:-0}" == 1 ]]; then
    printf '\033[?25h\033[?1049l'
    __ui_screen_active=0
  fi
  if [[ -n "${__ui_old_exit:-}" ]]; then eval "$__ui_old_exit"; else trap - EXIT; fi
  if [[ -n "${__ui_old_int:-}" ]]; then eval "$__ui_old_int"; else trap - INT; fi
  if [[ -n "${__ui_old_term:-}" ]]; then eval "$__ui_old_term"; else trap - TERM; fi
}

_ui_screen_abort() {
  local __ui_screen_abort_status="$1"
  _ui_screen_close
  exit "$__ui_screen_abort_status"
}

# An unexpected shell exit must also run the EXIT handler that was present
# before this menu opened (for example, a caller's temporary-file cleanup).
_ui_screen_exit() {
  local __ui_screen_exit_status="$?"
  local __ui_screen_exit_previous="${__ui_old_exit:-}"
  _ui_screen_close
  if [[ -n "$__ui_screen_exit_previous" ]]; then
    eval "set -- ${__ui_screen_exit_previous#trap -- }"
    eval "$1"
  fi
  exit "$__ui_screen_exit_status"
}

# Read live geometry first. LINES/COLUMNS remain useful for redirected UI tests.
_ui_screen_size() {
  local -n __ui_size_height_ref="$1"
  local -n __ui_size_width_ref="$2"
  local __ui_size_size_height="${LINES:-24}"
  local __ui_size_size_width="${COLUMNS:-80}"
  local __ui_size_live_height __ui_size_live_width
  if [[ -t 1 ]] && read -r __ui_size_live_height __ui_size_live_width < <(stty size </dev/tty 2>/dev/null); then
    if [[ "$__ui_size_live_height" =~ ^[1-9][0-9]*$ && "$__ui_size_live_width" =~ ^[1-9][0-9]*$ ]]; then
      __ui_size_size_height="$__ui_size_live_height"
      __ui_size_size_width="$__ui_size_live_width"
    fi
  fi
  [[ "$__ui_size_size_height" =~ ^[1-9][0-9]*$ ]] || __ui_size_size_height=24
  [[ "$__ui_size_size_width" =~ ^[1-9][0-9]*$ ]] || __ui_size_size_width=80
  __ui_size_height_ref="$__ui_size_size_height"
  __ui_size_width_ref="$__ui_size_size_width"
}
