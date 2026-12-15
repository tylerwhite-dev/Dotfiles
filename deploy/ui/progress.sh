#!/usr/bin/env bash

# Frame selection is independent of the caller's clock and redraw loop.
_ui_spinner_frame() {
  [[ $# == 2 && $2 =~ ^(0|[1-9][0-9]{0,17})$ ]] || return 2
  ((${#ui_timeline_frames[@]} && ui_timeline_frame_milliseconds > 0)) || return 2
  local __ui_frame_result_name="$1"
  local __ui_frame_elapsed_milliseconds="$2"
  local __ui_frame_frame_count="${#ui_timeline_frames[@]}"
  local __ui_frame_frame_index=$((__ui_frame_elapsed_milliseconds / ui_timeline_frame_milliseconds))

  printf -v "$__ui_frame_result_name" '%s' \
    "${ui_timeline_frames[__ui_frame_frame_index % __ui_frame_frame_count]}"
}

ui_spinner_frame() {
  (($# == 2)) || return 2
  _ui_scalar_output "$1" || return
  _ui_spinner_frame "$@"
}

# Print one frame without a newline, suitable for inline composition.
ui_spinner() {
  local __ui_marker
  (($# == 1)) || return 2
  _ui_spinner_frame __ui_marker "$1" || return
  printf '%s%s%s' "$ui_color_comment" "$__ui_marker" "$ui_color_reset"
}

# Draw current/total as a fixed-width bar and integer percentage.
ui_progress_bar() {
  [[ $# -ge 2 && $# -le 3 && $1 =~ ^(0|[1-9][0-9]{0,13})$ &&
    $2 =~ ^[1-9][0-9]{0,13}$ && ${3-20} =~ ^[1-9][0-9]{0,3}$ ]] || return 2
  (($1 <= $2)) || return 2
  local __ui_width=${3-20} __ui_done __ui_left
  local __ui_count=$(($1 * __ui_width / $2))
  printf -v __ui_done '%*s' "$__ui_count" ''
  printf -v __ui_left '%*s' "$((__ui_width - __ui_count))" ''
  printf '[%s%s%s%s] %3d%%' "$ui_color_selected" "${__ui_done// /█}" \
    "$ui_color_reset" "${__ui_left// /░}" "$(($1 * 100 / $2))"
}
