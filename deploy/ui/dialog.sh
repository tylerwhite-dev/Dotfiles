#!/usr/bin/env bash

# Modal panel with actions. The first action is focused initially.
ui_dialog() {
  (($# >= 4)) || return 2
  _ui_scalar_output "$1" || return
  local __ui_result="$1" __ui_title="$2" __ui_body="$3" __ui_status=0 __ui_choice
  shift 3
  _ui_screen_open || return
  if ui_panel "$__ui_title" "$__ui_body"; then
    _ui_choose __ui_choice 0 cancel "$@" || __ui_status=$?
  else
    __ui_status=$?
  fi
  _ui_screen_close
  ((__ui_status == 0)) || return "$__ui_status"
  printf -v "$__ui_result" '%d' "$__ui_choice"
}
