#!/usr/bin/env bash

# Render only visible rows that fit on screen, keeping focus in view.
_ui_tree_draw() {
  local -n __ui_rows="$1" __ui_levels="$2" __ui_expanded="$3" __ui_indices="$4" __ui_top="$6"
  local __ui_h __ui_w __ui_row __ui_node __ui_depth __ui_mark __ui_line __ui_prefix __ui_color
  _ui_screen_size __ui_h __ui_w
  if (($5 < __ui_top)); then __ui_top=$5; fi
  if (($5 >= __ui_top + __ui_h)); then __ui_top=$(($5 - __ui_h + 1)); fi
  printf '\033[H\033[2J'
  for ((__ui_row=__ui_top; __ui_row<${#__ui_indices[@]} && __ui_row<__ui_top+__ui_h; __ui_row++)); do
    __ui_node=${__ui_indices[__ui_row]}
    __ui_depth=${__ui_levels[__ui_node]}
    __ui_mark=' '
    if ((${__ui_levels[__ui_node+1]:-0} > __ui_depth)); then
      __ui_mark='▸'
      if ((${__ui_expanded[__ui_node]:-0})); then __ui_mark='▾'; fi
    fi
    __ui_prefix='  '
    __ui_color=''
    if ((__ui_row == $5)); then
      __ui_prefix='› '
      __ui_color=$ui_color_selected
    fi
    printf -v __ui_line '%s%*s%s %s' "$__ui_prefix" "$((2 * __ui_depth))" '' \
       "$__ui_mark" "${__ui_rows[__ui_node]}"
    _ui_truncate __ui_line "$__ui_line" "$((__ui_w - 1))"
    printf '\033[%d;1H%s%s%s' "$((__ui_row - __ui_top + 1))" "$__ui_color" "$__ui_line" "$ui_color_reset"
  done
}

# Preorder traversal. Skip descendants of each collapsed node.
_ui_tree_run() {
  local -n __ui_depths="$2"
  local -a __ui_open=() __ui_visible=()
  local __ui_focus=0 __ui_first=0 __ui_count=${#__ui_depths[@]}
  local __ui_i __ui_skip __ui_index __ui_key __ui_level
  while true; do
    __ui_visible=()
    __ui_skip=$__ui_count
    for ((__ui_i=0; __ui_i<__ui_count; __ui_i++)); do
      if ((__ui_depths[__ui_i] > __ui_skip)); then continue; fi
      __ui_visible+=("$__ui_i")
      __ui_skip=${__ui_depths[__ui_i]}
      if ((${__ui_open[__ui_i]:-0})); then __ui_skip=$__ui_count; fi
    done
    _ui_tree_draw "$1" "$2" __ui_open __ui_visible "$__ui_focus" __ui_first
    __ui_index=${__ui_visible[__ui_focus]}
    __ui_level=${__ui_depths[__ui_index]}
    _ui_read_key __ui_key || return
    case "$__ui_key" in
      escape) return 130 ;;
      enter) printf -v "$3" '%d' "$__ui_index"; return 0 ;;
      up) if ((__ui_focus)); then __ui_focus=$((__ui_focus - 1)); fi ;;
      down) if ((__ui_focus + 1 < ${#__ui_visible[@]})); then ((__ui_focus += 1)); fi ;;
      right|space)
        if ((${__ui_depths[__ui_index+1]:-0} > __ui_level)); then
          if ((! ${__ui_open[__ui_index]:-0})); then
            __ui_open[__ui_index]=1
          elif [[ "$__ui_key" == space ]]; then
            __ui_open[__ui_index]=0
          else
            ((__ui_focus += 1))
          fi
        fi ;;
      left)
        if ((${__ui_open[__ui_index]:-0})); then
          __ui_open[__ui_index]=0
        elif ((__ui_level)); then
          while ((__ui_depths[__ui_visible[__ui_focus]] >= __ui_level)); do
            __ui_focus=$((__ui_focus - 1))
          done
        fi ;;
    esac
  done
}

# Select an original array index. Roots have depth zero.
ui_tree() {
  (($# == 3)) || return 2
  [[ "$1" != "$2" && "$1" != "$3" && "$2" != "$3" ]] || return 1
  _ui_scalar_output "$1" || return
  _ui_valid_name "$2" && _ui_array_type "$2" a || return 2
  _ui_valid_name "$3" && _ui_array_type "$3" a || return 2
  local -n __ui_nodes="$2" __ui_depth_values="$3"
  local __ui_n=${#__ui_nodes[@]} __ui_pos __ui_max=0 __ui_status=0
  ((__ui_n && __ui_n == ${#__ui_depth_values[@]})) || return 2
  for ((__ui_pos=0; __ui_pos<__ui_n; __ui_pos++)); do
    [[ -n "${__ui_nodes[__ui_pos]-}" && "${__ui_nodes[__ui_pos]}" != *[[:cntrl:]]* &&
      ${__ui_depth_values[__ui_pos]-} =~ ^(0|[1-9][0-9]{0,8})$ ]] || return 2
    ((__ui_depth_values[__ui_pos] <= __ui_max)) || return 2
    __ui_max=$((__ui_depth_values[__ui_pos] + 1))
  done
  _ui_screen_open || return
  _ui_tree_run "$2" "$3" "$1" || __ui_status=$?
  _ui_screen_close
  return "$__ui_status"
}
