#!/usr/bin/env bash

# Called with tracing suspended. Keep the candidate private until Enter.
_ui_read_masked() {
  local __ui_char __ui_candidate=''
  while IFS= read -rsn1 __ui_char; do
    case "$__ui_char" in
      ''|$'\r') printf -v "$1" '%s' "$__ui_candidate"; return 0 ;;
      $'\004') return 130 ;;
      $'\b'|$'\177')
        if [[ -n "$__ui_candidate" ]]; then
          __ui_candidate=${__ui_candidate%?}
          printf '\b \b'
        fi ;;
      $'\025')
        while [[ -n "$__ui_candidate" ]]; do
          __ui_candidate=${__ui_candidate%?}
          printf '\b \b'
        done ;;
      $'\033')
        # Consume terminal key sequences so arrow keys do not insert "[A", etc.
        if IFS= read -rsn1 -t 0.2 __ui_char && [[ "$__ui_char" == '[' || "$__ui_char" == O ]]; then
          while IFS= read -rsn1 -t 0.2 __ui_char; do
            [[ "$__ui_char" == [0-9\;] ]] || break
          done
        fi ;;
      [[:cntrl:]]) continue ;;
      *)
        __ui_candidate+="$__ui_char"
        printf '*' ;;
    esac
  done
  return 130
}

# Commit only a complete line. Redirected output must not reveal password length.
_ui_input() {
  local -
  set +x
  (($# == 3)) || return 2
  _ui_scalar_output "$2" || return
  local __ui_line='' __ui_status=0
  printf '%s%s%s ' "$ui_color_question" "$3" "$ui_color_reset"
  if [[ "$1" == visible ]]; then
    IFS= read -r __ui_line || __ui_status=130
  elif ui_is_interactive; then
    _ui_read_masked __ui_line || __ui_status=$?
  else
    IFS= read -rs __ui_line || __ui_status=130
  fi
  if [[ "$1" == hidden || ! -t 0 ]]; then printf '\n'; fi
  ((__ui_status == 0)) || return "$__ui_status"
  printf -v "$2" '%s' "$__ui_line"
}

ui_text_input() {
  _ui_input visible "$@"
}

ui_password_input() {
  _ui_input hidden "$@"
}
