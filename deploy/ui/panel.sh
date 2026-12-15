#!/usr/bin/env bash

# Box a title and multiline plain text, clipping each line to the terminal.
ui_panel() {
  (($# == 2)) || return 2
  local __ui_height __ui_columns __ui_width=0 __ui_line __ui_border
  local -a __ui_lines
  _ui_screen_size __ui_height __ui_columns
  ((__ui_columns >= 6)) || return 2
  mapfile -t __ui_lines <<< "$1"$'\n'"$2"
  for __ui_line in "${__ui_lines[@]}"; do
    [[ "$__ui_line" != *[[:cntrl:]]* ]] || return 2
    if ((${#__ui_line} > __ui_width)); then __ui_width=${#__ui_line}; fi
  done
  if ((__ui_width > __ui_columns - 5)); then __ui_width=$((__ui_columns - 5)); fi
  printf -v __ui_border '%*s' "$((__ui_width + 2))" ''
  __ui_border=${__ui_border// /─}
  printf '┌%s┐\n' "$__ui_border"
  local __ui_color="$ui_color_heading"
  for __ui_line in "${__ui_lines[@]}"; do
    _ui_truncate __ui_line "$__ui_line" "$__ui_width"
    printf '│ %s%s%s%*s │\n' "$__ui_color" "$__ui_line" "$ui_color_reset" \
    "$((__ui_width - ${#__ui_line}))" ''
    __ui_color=''
  done
  printf '└%s┘\n' "$__ui_border"
}
