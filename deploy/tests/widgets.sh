#!/usr/bin/env bash
set -Eeuo pipefail

script_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
export NO_COLOR=1
LINES=24 COLUMNS=80
# shellcheck source=../ui/ui.sh
source "${script_root}/ui/ui.sh"
trap 'printf "Widget assertion failed at line %d\n" "$LINENO" >&2' ERR

expect_status() {
  local expected=$1 status=0
  shift
  "$@" </dev/null >/dev/null || status=$?
  [[ $status == "$expected" ]]
}

[[ "$(ui_stage Title Meta; printf .)" == $'\nTitle\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\nMeta\n\n.' ]]
[[ "$(ui_divider 3)" == '━━━' ]]
[[ "$(ui_header Title; ui_description Meta)" == $'Title\nMeta' ]]
[[ "$(ui_progress_bar 0 2 4)" == '[░░░░]   0%' ]]
[[ "$(ui_progress_bar 1 2 4)" == '[██░░]  50%' ]]
[[ "$(ui_progress_bar 2 2 4)" == '[████] 100%' ]]
expect_status 2 ui_progress_bar 1 0
expect_status 2 ui_progress_bar 4 3
expect_status 2 ui_progress_bar 1 2 -1
ui_timeline_frame frame 300
[[ "$(ui_spinner 300)" == "$frame" ]]
expect_status 2 ui_spinner -1

headers=(Name ID)
[[ "$(ui_table headers 'A B' 1 Alpha 2)" == $'Name   ID\nA B    1\nAlpha  2' ]]
expect_status 2 ui_table headers missing
[[ "$(COLUMNS=8 ui_panel Hi $'abc\nlonger')" == $'┌─────┐\n│ Hi  │\n│ abc │\n│ lo… │\n└─────┘' ]]

# Formatting is literal even for format specifiers, empty columns and UTF-8.
[[ "$(ui_table headers)" == 'Name  ID' ]]
[[ "$(ui_table headers 'ёж' '90%' '' '%s')" == $'Name  ID\nёж    90%\n      %s' ]]
empty=()
declare -A keyed=([one]=Name)
declare -n header_alias=headers
for invalid in empty keyed header_alias absent; do
  expect_status 2 ui_table "$invalid"
done
expect_status 2 ui_table headers $'bad\ncell' value
expect_status 2 ui_panel Title $'bad\tcell'
[[ "$(COLUMNS=6 ui_panel Long X)" == $'┌───┐\n│ … │\n│ X │\n└───┘' ]]
[[ "$(ui_panel A $'1\n\n3')" == $'┌───┐\n│ A │\n│ 1 │\n│   │\n│ 3 │\n└───┘' ]]
for width in 0 01 -1 10000 '1+1' ''; do
  expect_status 2 ui_divider "$width"
  expect_status 2 ui_progress_bar 0 1 "$width"
done
[[ "$(ui_progress_bar 1 3 5; printf .)" == '[█░░░░]  33%.' ]]
[[ "$(ui_progress_bar 0 1)" == '[░░░░░░░░░░░░░░░░░░░░]   0%' ]]
expect_status 2 ui_progress_bar -1 10
expect_status 2 ui_progress_bar 1 '2+2'

# Distinct frames make off-by-one errors visible even with a repeating theme.
(
  ui_timeline_frames=(A B C)
  ui_timeline_frame_milliseconds=10
  [[ "$(ui_spinner 0; ui_spinner 9; ui_spinner 10; ui_spinner 29; ui_spinner 30)" == AABCA ]]
  ui_spinner_frame frame 20
  [[ $frame == C ]]
  ui_timeline_frame frame 40
  [[ $frame == B ]]
  ui_timeline_frame_milliseconds=0
  expect_status 2 ui_spinner_frame frame 0
  [[ $frame == B ]]
  ui_timeline_frame_milliseconds=10
  ui_timeline_frames=()
  expect_status 2 ui_spinner 0
)

# Use visible tokens to verify reset boundaries without depending on a TTY.
(
  ui_color_heading='<h>' ui_color_hint='<d>' ui_color_reset='</>'
  [[ "$(ui_stage A B)" == $'\n<h>A</>\n<h>━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━</>\n<d>B</>' ]]
  [[ "$(ui_table headers A 1)" == $'<h>Name  ID</>\nA     1' ]]
)

answer=''
ui_text_input answer Name <<< '  a\b  ' >/dev/null
[[ $answer == '  a\b  ' ]]
expect_status 130 ui_text_input answer Name
[[ $answer == '  a\b  ' ]]
declare -i number=1
expect_status 2 ui_password_input number Secret
expect_status 2 ui_text_input 'answer[0]' Name
# Redirected input and output reveal neither the password nor its length.
[[ "$(ui_password_input answer Secret <<< sample; printf .)" == $'Secret \n.' ]]
output="$(
  { set -x; ui_password_input answer Secret; set +x; } 2>&1 <<< '  a\b  '
  [[ $answer == '  a\b  ' ]]
)"
[[ "$output" == *'Secret '* && "$output" != *'a\b'* ]]

# Exercise the interactive reader with scripted keys and capture every byte.
(
  ui_is_interactive() { return 0; }
  check_mask() {
    local result=previous status=0
    ui_password_input result Secret < <(printf '%s' "$1") || status=$?
    [[ $result == "$2" && $status == "$3" ]] || printf 'unexpected result or status'
    printf .
  }
  [[ "$(check_mask $'Я 7!\n' 'Я 7!' 0)" == $'Secret ****\n.' ]]
  [[ "$(check_mask $'\177q\bя\177a\n' a 0)" == $'Secret *\b \b*\b \b*\n.' ]]
  [[ "$(check_mask $'ab\025x\n' x 0)" == $'Secret **\b \b\b \b*\n.' ]]
  [[ "$(check_mask $'a\033[D\033[3~b\n' ab 0)" == $'Secret **\n.' ]]
  [[ "$(check_mask $'\n' '' 0)" == $'Secret \n.' ]]
  [[ "$(check_mask 'abc' previous 130)" == $'Secret ***\n.' ]]
  [[ "$(check_mask $'ab\004' previous 130)" == $'Secret **\n.' ]]
  trace="$({ set -x; ui_password_input answer Secret; set +x; } 2>&1 <<< 'dummy42')"
  [[ $trace == *'Secret *******'* && $trace != *dummy42* ]]
)

# A partial line at EOF is not confirmation. A blank line is.
readonly locked=unchanged
declare -n alias_answer=answer
for widget in ui_text_input ui_password_input; do
  answer=previous
  status=0
  "$widget" answer Prompt < <(printf partial) >/dev/null || status=$?
  [[ $status == 130 && $answer == previous ]]
  for invalid in locked alias_answer headers keyed __ui_private; do
    expect_status 2 "$widget" "$invalid" Prompt
  done
  [[ $answer == previous ]]
  "$widget" answer Prompt <<< '' >/dev/null
  [[ -z $answer ]]
  {
    "$widget" answer Prompt
    IFS= read -r remaining
  } <<< $'one %s\ntwo' >/dev/null
  [[ $answer == 'one %s' && $remaining == two ]]
done

before="$(trap -p EXIT)"
ui_dialog answer Title Body Cancel OK <<< $'\033[B\n' >/dev/null
[[ $answer == 1 && "$(trap -p EXIT)" == "$before" ]]
expect_status 130 ui_dialog answer Title Body OK
status=0
ui_dialog answer Title Body OK < <(printf '\033') >/dev/null || status=$?
[[ $status == 130 && $answer == 1 ]]
COLUMNS=4 expect_status 2 ui_dialog answer Title Body OK
[[ ${__ui_screen_active:-0} == 0 ]]
[[ $answer == 1 ]]

labels=(Root Branch Leaf Other)
depths=(0 1 2 0)
bad=(0 2 1 0)
expect_status 2 ui_tree answer labels bad
expect_status 1 ui_tree labels labels depths
expect_status 130 ui_tree answer labels depths
[[ $answer == 1 ]]
right=$'\033[C' left=$'\033[D' down=$'\033[B'
LINES=1 ui_tree answer labels depths <<< "$right$right$right$right" >/dev/null
[[ $answer == 2 ]]
ui_tree answer labels depths <<< "$right$down $down$left$left$left$left$down" >/dev/null
[[ $answer == 3 && "$(trap -p EXIT)" == "$before" ]]
status=0
ui_tree answer labels depths < <(printf '\033') >/dev/null || status=$?
[[ $status == 130 && $answer == 3 ]]
# Invalid tree data must fail before entering the alternate screen.
sparse=([0]=Root [2]=Gap)
pair=(0 1)
for invalid in '1 1' '0 -1' '0 01' '0 x' '0 2'; do
  read -ra levels <<< "$invalid"
  expect_status 2 ui_tree answer headers levels
done
expect_status 2 ui_tree answer labels pair
expect_status 2 ui_tree answer sparse pair
expect_status 2 ui_tree answer empty pair
expect_status 2 ui_tree answer labels keyed
expect_status 2 ui_tree answer header_alias pair
expect_status 2 ui_tree locked labels depths
[[ $answer == 3 ]]
[[ -z "$(ui_tree answer labels bad </dev/null || :)" ]]

# Check both rendered visibility and original indices after navigation.
up=$'\033[A'
closed="$(ui_tree answer labels depths <<< '')"
[[ $closed == *'› ▸ Root'* && $closed == *Other* && $closed != *Branch* && $closed != *Leaf* ]]
opened="$(ui_tree answer labels depths <<< "$right")"
[[ $opened == *'› ▾ Root'* && $opened == *'▸ Branch'* && $opened != *Leaf* ]]
ui_tree answer labels depths <<< "$up$left" >/dev/null
[[ $answer == 0 ]]
ui_tree answer labels depths <<< "$down$down" >/dev/null
[[ $answer == 3 ]]
LINES=1 ui_tree answer labels depths <<< "$down$up" >/dev/null
[[ $answer == 0 ]]
ui_tree answer labels depths <<< "$right$down$right$down$left" >/dev/null
[[ $answer == 1 ]]
# Reopening the root preserves nested expansion within this session.
ui_tree answer labels depths <<< "$right$down$right$up  $down$down" >/dev/null
[[ $answer == 2 ]]
ui_dialog answer Title Body A B C <<< "$up" >/dev/null
[[ $answer == 2 ]]
ui_dialog answer Title Body A B C <<< "$up$down" >/dev/null
[[ $answer == 0 ]]

# Check actual escape sequences and trap preservation across nested attempts.
(
  trap ':' EXIT
  trap 'true' INT
  trap 'true' TERM
  saved="$(trap -p EXIT INT TERM)"
  for widget in ui_tree ui_dialog; do
    args=(answer labels depths)
    if [[ $widget == ui_dialog ]]; then args=(answer Title Body OK); fi
    screen="$("$widget" "${args[@]}" <<< '')"
    [[ $screen == $'\033[?1049h\033[?25l'*$'\033[?25h\033[?1049l' ]]
    answer=unchanged
    expect_status 130 "$widget" "${args[@]}"
    [[ "$(trap -p EXIT INT TERM)" == "$saved" && $answer == unchanged ]]
    _ui_screen_open >/dev/null
    active="$(trap -p EXIT INT TERM)"
    expect_status 2 "$widget" "${args[@]}"
    [[ "$(trap -p EXIT INT TERM)" == "$active" && $answer == unchanged ]]
    _ui_screen_close >/dev/null
    [[ "$(trap -p EXIT INT TERM)" == "$saved" ]]
  done
)

printf 'Widget tests passed.\n'
