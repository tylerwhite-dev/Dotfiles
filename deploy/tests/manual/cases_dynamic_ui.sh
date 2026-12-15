#!/usr/bin/env bash

# Also support running this case file directly from the repository root.
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  exec bash "$(dirname -- "${BASH_SOURCE[0]}")/dynamic_ui.sh" "$@"
fi

declare -A checkbox_texts=()
questionnaire_multiselect_texts checkbox_texts

_text_sample() {
  local entered=''
  ui_text_input entered "Sample:" || return
  printf '  Received [%s]\n' "$entered"
  [[ "$entered" == "$1" ]]
}

run_ui_text_input() {
  _series_begin ui_text_input "Check visible editing and the text between brackets"
  _case 'Type Пакет 50% and press Enter' _text_sample 'Пакет 50%'
  _case 'Type one space, demo\tools, then one space and Enter' _text_sample ' demo\tools '
  _case 'Press Enter without typing, expect []' _text_sample ''
  _series_end
}

_password_sample() {
  local -
  set +x
  local entered=''
  ui_password_input entered "Dummy password:" || return
  if [[ "$entered" != "$1" ]]; then
    _test_msg "  Sample did not match."
    return 1
  fi
  _test_msg "  Sample matched. Check that typing is visible at the rating prompt."
}

run_ui_password_input() {
  _series_begin ui_password_input "Use only dummy values. Expect one star per character and no plaintext"
  _case 'Type Demo-42! and press Enter. Expect eight stars' _password_sample 'Demo-42!'
  _case 'Type Я7, press Backspace, then Enter. Two stars should become one' _password_sample 'Я'
  _case 'Press Enter for an empty password. Expect no stars' _password_sample ''
  _series_end
}

_dialog_sample() {
  local choice=unchanged
  local -a options=('Preview' 'Apply later' 'Cancel')
  ui_dialog choice "Demo profile" $'3 packages selected\nNo changes will be made.' "${options[@]}" || return
  _test_msg "  Selected index $choice → ${options[choice]}"
  [[ "$choice" == "$1" ]]
}

# Escape should restore the screen and leave the caller's result intact.
_cancel_sample() {
  local widget="$1" choice=unchanged status=0
  shift
  "$widget" choice "$@" || status=$?
  _test_msg "  Status $status, result $choice"
  [[ "$status" == 130 && "$choice" == unchanged ]]
}

run_ui_dialog() {
  _series_begin ui_dialog "Check the panel, focused action and return to the original screen"
  _case_screen "Enter accepts Preview (index 0)" _dialog_sample 0
  _case_screen "Down, Enter selects Apply later (index 1)" _dialog_sample 1
  _case_screen "Up wraps to Cancel, Enter confirms the action (index 2)" _dialog_sample 2
  _case_screen "Esc dismisses the dialog without choosing an action (130)" \
    _cancel_sample ui_dialog "Preview" "Press Esc" OK
  _series_end
}

_tree_sample() {
  local expected="$1" choice=unchanged
  local -n nodes="$2"
  ui_tree choice "$2" "$3" || return
  _test_msg "  Selected index $choice → ${nodes[choice]}"
  [[ "$choice" == "$expected" ]]
}

run_ui_tree() {
  local -a labels=(Development Editors Neovim 'VS Code' Git Медиа VLC)
  local -a depths=(0 1 2 2 1 0 1)
  local -a many_labels=() many_depths=()
  local i
  _series_begin ui_tree "Branches start collapsed. Confirm with Enter and check the original index"
  _case_screen "Down, Enter skips the hidden descendants and selects Медиа (5)" \
    _tree_sample 5 labels depths
  _case_screen "Right four times, Enter selects Neovim (2)" \
    _tree_sample 2 labels depths
  _case_screen "Space, Down, Space, Down, Left, Enter returns to Editors (1)" \
    _tree_sample 1 labels depths
  _case_screen "Space twice collapses Development again. Down, Enter selects Медиа (5)" \
    _tree_sample 5 labels depths
  for ((i=1; i<=60; i++)); do
    many_labels+=("Package $i")
    many_depths+=(0)
  done
  _case_screen "In a short window, scroll down to Package 30, then Up and Enter for Package 29 (28)" \
    _tree_sample 28 many_labels many_depths
  _case_screen "Expand a branch, then Esc. Expect status 130 and unchanged result" \
    _cancel_sample ui_tree labels depths
  _series_end
}

_progress_animation() {
  local i
  for ((i=0; i<=20; i++)); do
    printf '\r'
    ui_progress_bar "$i" 20 || return
    sleep 0.1
  done
}

run_ui_progress_bar() {
  _series_begin ui_progress_bar "Watch one line update without trailing characters"
  _case "Progress grows from 0% to 100% in steps of 5%" _progress_animation
  _series_end
}

_spinner_animation() {
  local i
  for ((i=0; i<2*${#ui_timeline_frames[@]}; i++)); do
    printf '\r\033[2K'
    ui_spinner "$((i * ui_timeline_frame_milliseconds))" || return
    printf '  Checking packages'
    sleep 0.1
  done
  printf '\r\033[2KDone'
}

run_ui_spinner() {
  _series_begin ui_spinner "Watch two cycles, then check that only Done remains"
  _case "Active theme with a stationary label" _spinner_animation
  local -a ui_timeline_frames=('|' '/' '-' '\')
  _case "ASCII rotation with a stationary label" _spinner_animation
  _series_end
}

_select_minimal() {
  local choice="" status=0
  local -a options=(one two three)
  ui_select choice "Choose a package:" "" 0 minimal "${options[@]}" || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _test_msg "  Selected: index ${choice} → ${options["$choice"]}"
}

_select_default() {
  local choice="" status=0
  local -a options=(one two three)
  ui_select choice "Choose a package:" "" 1 default "${options[@]}" || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _test_msg "  Selected: index ${choice} → ${options["$choice"]}"
}

_select_detail() {
  local choice="" status=0
  local -a options=(one two three)
  ui_select choice "Choose a package:" $'Details\n  Additional packages will be installed' 0 minimal "${options[@]}" || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _test_msg "  Selected: index ${choice} → ${options["$choice"]}"
}

_select_many() {
  local choice="" status=0
  local -a options=()
  local i
  for ((i = 0; i < 40; i++)); do
    options+=("Package ${i}")
  done
  ui_select choice "Pick one of forty:" "" 0 minimal "${options[@]}" || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _test_msg "  Selected: index ${choice} → ${options["$choice"]}"
}

_select_single() {
  local choice="" status=0
  local -a options=("only option")
  ui_select choice "Pick the single option:" "" 0 minimal "${options[@]}" || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _test_msg "  Selected: index ${choice} → ${options["$choice"]}"
}

_select_special() {
  local choice="" status=0
  local -a options=(
    "Package with spaces & ampersands"
    "Unicode äöü × ⇒"
    "plain"
  )
  ui_select choice "Which unusual option?" "" 0 minimal "${options[@]}" || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _test_msg "  Selected: index ${choice} → ${options["$choice"]}"
}

_select_yesno() {
  local choice="" status=0
  ui_select choice "Install development tools? (1/3)" \
    $'Description\n  Essential toolchain and helpers' 0 minimal "Yes" "No" || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  if ((choice == 0)); then
    _test_msg "  → Yes"
  else
    _test_msg "  → No"
  fi
}

_select_no_options() {
  local choice="" status=0
  ui_select choice "Prompt" "" 0 minimal || status=$?
  printf '\n'
  _test_msg "  Exit code with no options: ${status} (expected 2)"
}

run_ui_select() {
  _series_begin "ui_select" \
    "single-choice menu: navigation, default highlight, detail, many options"
  _case "Minimal style, 3 options (navigate with arrows, confirm with Enter)" \
    _select_minimal
  _case "Default style (separator), 3 options, default highlight at index 1" \
    _select_default
  _case "Detail text below the prompt, 3 options" \
    _select_detail
  _case "Yes/no questionnaire question: 2 options (Yes/No), Enter picks default = Yes" \
    _select_yesno
  _case "Many options (40): navigate across the whole list and past the edges" \
    _select_many
  _case "Single option" \
    _select_single
  _case "Long options and special characters" \
    _select_special
  _case "No options: must be rejected with exit code 2" \
    _select_no_options
  _series_end
}

_multiselect_done() {
  local -a items=("$@")
  local count=${#items[@]}
  local list=""
  if ((count > 0)); then
    printf -v list ' %s' "${items[@]}"
    list="${list# }"
  else
    list="none"
  fi
  _test_msg "  Selected ${count}: ${list}"
}

_multiselect_all() {
  local -a chosen=()
  local status=0
  ui_multiselect chosen "Select packages:" checkbox_texts alpha beta gamma || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _multiselect_done "${chosen[@]}"
}

_multiselect_two() {
  local -a chosen=()
  local status=0
  ui_multiselect chosen "Select packages:" checkbox_texts alpha beta gamma || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _multiselect_done "${chosen[@]}"
}

_multiselect_none() {
  local -a chosen=()
  local status=0
  ui_multiselect chosen "Select packages:" checkbox_texts alpha beta gamma || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _multiselect_done "${chosen[@]}"
}

_multiselect_many() {
  local -a chosen=()
  local status=0
  local -a options=()
  local i
  for ((i = 0; i < 25; i++)); do
    options+=("pkg-${i}")
  done
  ui_multiselect chosen "Select packages:" checkbox_texts "${options[@]}" || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _multiselect_done "${chosen[@]}"
}

_multiselect_duplicates() {
  local -a chosen=()
  local status=0
  ui_multiselect chosen "Select packages:" checkbox_texts dup dup other || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _multiselect_done "${chosen[@]}"
}

_multiselect_no_options() {
  local -a chosen=()
  local status=0
  ui_multiselect chosen "Select packages:" checkbox_texts || status=$?
  printf '\n'
  _test_msg "  Exit code with no packages: ${status} (expected 2)"
}

run_ui_multiselect() {
  _series_begin "ui_multiselect" \
    "checkbox list: Space toggle, All shortcut, count line, selection summary"
  _case_screen "Press Space on All, then Enter: result must list every package and never include All" \
    _multiselect_all
  _case_screen "Toggle two by hand: result must list exactly those two, count '2 items selected'" \
    _multiselect_two
  _case_screen "Press Enter immediately: 'No items selected', result empty" \
    _multiselect_none
  _case_screen "Many packages (25): browse, toggle several, check result ordering" \
    _multiselect_many
  _case_screen "Duplicate names: each occurrence can be selected independently" \
    _multiselect_duplicates
  _case "No packages: must be rejected with exit code 2" \
    _multiselect_no_options
  _series_end
}

_grouped_rows=(
  'Dev tools'
  'go' 'nvm' 'rustup'
  'Media'
  'yt-dlp' 'ffmpeg'
)
_grouped_kinds=(g i i i g i i)

_grouped_choose() {
  local -a chosen=()
  local status=0
  ui_multiselect_grouped chosen "Select packages:" checkbox_texts \
    _grouped_rows _grouped_kinds || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _multiselect_done "${chosen[@]}"
}

_multiselect_group_header() {
  _grouped_choose
}

_multiselect_group_toggle() {
  _grouped_choose
}

_multiselect_group_partial() {
  _grouped_choose
}

_multiselect_group_all() {
  _grouped_choose
}

_multiselect_group_mixed() {
  _grouped_choose
}

_multiselect_group_scroll() {
  local -a rows=('Long group') kinds=(g) chosen=()
  local i status=0
  for ((i=1; i<=30; i++)); do
    rows+=("package-${i}")
    kinds+=(i)
  done
  ui_multiselect_grouped chosen "Select packages:" checkbox_texts rows kinds || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _multiselect_done "${chosen[@]}"
}

_multiselect_group_real() {
  local -a chosen=()
  local status=0
  local -a rows=()
  local -a kinds=()
  if ! catalog_package_rows rows kinds homebrew_extended macos brew; then
    _test_msg "  catalog_package_rows failed"
    return 1
  fi
  ui_multiselect_grouped chosen "Select extra packages:" checkbox_texts rows kinds || status=$?
  printf '\n'
  if ((status != 0)); then
    _test_msg "  Menu exited with code ${status}"
    return "$status"
  fi
  _multiselect_done "${chosen[@]}"
}

run_ui_multiselect_grouped() {
  _series_begin "ui_multiselect_grouped" \
    "grouped checkbox list: group headers, tri-state, no All row, real catalog"
  _case_screen "Press Enter immediately: first group focused, no All row, result empty" \
    _multiselect_group_header
  _case_screen "Space on a group header: selects exactly that group, header shows [x], count matches" \
    _multiselect_group_toggle
  _case_screen "Toggle one item inside a group: header shows [-], only that item selected" \
    _multiselect_group_partial
  _case_screen "Toggle the first group on and off with Space" \
    _multiselect_group_all
  _case_screen "Select two groups, then clear one without changing the other" \
    _multiselect_group_mixed
  _case_screen "Long grouped list: navigate columns and see a repeated group heading" \
    _multiselect_group_scroll
  _case_screen "Real catalog (homebrew_extended): five groups render with the production package names" \
    _multiselect_group_real
  _series_end
}
