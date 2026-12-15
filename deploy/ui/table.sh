#!/usr/bin/env bash

# Header array defines column count. Remaining arguments are row-major cells.
ui_table() {
  (($#)) || return 2
  _ui_valid_name "$1" && _ui_array_type "$1" a || return 2
  local -n __ui_titles="$1"
  shift
  local __ui_cols=${#__ui_titles[@]} __ui_i __ui_col __ui_cell __ui_pad
  ((__ui_cols && $# % __ui_cols == 0)) || return 2
  local -a __ui_cells=("${__ui_titles[@]}" "$@") __ui_widths=()
  for __ui_i in "${!__ui_cells[@]}"; do
    __ui_col=$((__ui_i % __ui_cols))
    __ui_cell=${__ui_cells[__ui_i]}
    [[ "$__ui_cell" != *[[:cntrl:]]* ]] || return 2
    if ((${#__ui_cell} > ${__ui_widths[__ui_col]:-0})); then
      __ui_widths[__ui_col]=${#__ui_cell}
    fi
  done
  for __ui_i in "${!__ui_cells[@]}"; do
    __ui_col=$((__ui_i % __ui_cols))
    __ui_cell=${__ui_cells[__ui_i]}
    if ((__ui_i == 0)); then printf '%s' "$ui_color_heading"; fi
    printf '%s' "$__ui_cell"
    if ((__ui_col + 1 == __ui_cols)); then
      if ((__ui_i + 1 == __ui_cols)); then printf '%s' "$ui_color_reset"; fi
      printf '\n'
    else
      __ui_pad=$((${__ui_widths[__ui_col]:-0} - ${#__ui_cell} + 2))
      printf '%*s' "$__ui_pad" ''
    fi
  done
}
