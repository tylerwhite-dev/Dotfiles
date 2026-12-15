#!/usr/bin/env bash

# Each primitive writes exactly one line, without surrounding blank lines.
ui_header() {
  ui_heading_line "$1"
}

ui_divider() {
  local __ui_rule
  [[ ${1-48} =~ ^[1-9][0-9]{0,3}$ ]] || return 2
  printf -v __ui_rule '%*s' "${1-48}" ''
  ui_heading_line "${__ui_rule// /━}"
}

ui_description() {
  printf '%s%s%s\n' "$ui_color_hint" "$1" "$ui_color_reset"
}
