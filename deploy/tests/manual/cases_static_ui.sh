run_ui_header() {
  _series_begin ui_header "One heading line, with no separator or extra padding"
  _case "Short heading" ui_header "Development tools"
  _case "Cyrillic and literal percent sign" ui_header "Установка • 50% готово"
  _series_end
}

run_ui_divider() {
  _series_begin ui_divider "Continuous heavy line with no spaces"
  _case "Default width of 48" ui_divider
  _case "Short line of 12" ui_divider 12
  _case "Minimum width of one" ui_divider 1
  _series_end
}

run_ui_description() {
  _series_begin ui_description "Muted metadata with no indentation"
  _case "Platform and counts" ui_description "Fedora · 3 of 12 selected"
  _case "Literal path and format characters" ui_description 'Файл → C:\Demo\%s.txt'
  _series_end
}

run_ui_table() {
  local -a columns=(Package Source Status)
  local -a translated=(Имя Версия Готово)
  _series_begin ui_table "Aligned columns, highlighted headings and plain body rows"
  _case "A blank middle cell keeps the last column aligned" ui_table columns \
    'Git' 'brew' 'Installed' \
    'Visual Studio Code' 'cask' 'Pending' \
    'Local tools' '' 'Skipped'
  _case "Cyrillic names and literal percentages" ui_table translated \
    'Редактор' '1.2' '5%' 'Шрифт' '10.0.1' '100%'
  _case "No data rows, only the column headings" ui_table columns
  _series_end
}

run_ui_panel() {
  local long_line
  printf -v long_line '%*s' "$((${COLUMNS:-80} + 20))" ''
  _series_begin ui_panel "Closed corners, aligned sides and one space of inner padding"
  _case "Title wider than body" ui_panel "Development environment" "Ready"
  _case "Blank row between sections" ui_panel "Профиль" $'Пакеты: 12\n\nИсточник: Homebrew'
  _case "Long body ends with an ellipsis inside the right edge" \
    ui_panel "Preview" "Project/${long_line// /x}"
  _series_end
}

run_ui_progress_bar() {
  _series_begin ui_progress_bar "Check fill length and right-aligned percentage"
  _case "Empty, default width of 20" ui_progress_bar 0 8
  _case "One third, 3 of 10 cells filled and 33%" ui_progress_bar 1 3 10
  _case "Complete, all 20 cells filled and 100%" ui_progress_bar 8 8
  _series_end
}

_static_spinner_cycle() {
  local i
  for ((i=0; i<=${#ui_timeline_frames[@]}; i++)); do
    ui_spinner "$((i * ui_timeline_frame_milliseconds))" || return
    printf ' '
  done
}

run_ui_spinner() {
  _series_begin ui_spinner "One frame per interval, including the first frame of the next cycle"
  _case "Current theme, first and last symbols match" _static_spinner_cycle
  local -a ui_timeline_frames=('◴' '◷' '◶' '◵')
  _case "Custom cycle should read ◴ ◷ ◶ ◵ ◴" _static_spinner_cycle
  _series_end
}

run_ui_stage() {
  _series_begin "ui_stage" \
    "heading + separator + metadata; empty and long values"
  _case "Normal: title and metadata" \
    ui_stage "SYSTEM SETUP" "fedora · 8 procedures available"
  _case "Empty title, metadata only" \
    ui_stage "" "metadata-only"
  _case "Long title (> terminal width): wrap must not break separator" \
    ui_stage "This is a long stage heading that clearly exceeds typical terminal width and keeps stretching further" \
    "very long metadata string too"
  _case "Empty metadata" \
    ui_stage "SYSTEM SETUP" ""
  _case "Special characters and Cyrillic in title" \
    ui_stage "Настройка • системы <v1.0>? & (тест)" "arch · 3 procedures"
  _series_end
}

run_ui_summary_item() {
  _series_begin "ui_summary_item" \
    "summary row: ●/○ symbol, color, yes/no label"
  _case "selected=yes: green ● + yes_label" \
    ui_summary_item "Install packages" yes yes no
  _case "selected=no: dim ○ + no_label (red)" \
    ui_summary_item "Change default shell" no yes no
  _case "Custom yes/no_labels" \
    ui_summary_item "Install packages" yes "Установить" "Пропустить"
  _case "Empty label when selected=no" \
    ui_summary_item "" no yes no
  _case "Long label: line wrap behavior" \
    ui_summary_item "A long procedure label exceeding line width to check how summary wraps" yes installed skipped
  _case "Empty yes_label when selected=yes" \
    ui_summary_item "Install packages" yes "" "not selected"
  _series_end
}

run_ui_summary_item_packages() {
  _series_begin "ui_summary_item_packages" \
    "package summary row: count >0 vs =0, status"
  _case "count>0: green ● + colored status" \
    ui_summary_item_packages "Optional brew packages" 5 "5 selected"
  _case "count=0: dim ○ + plain status" \
    ui_summary_item_packages "Optional brew packages" 0 "no packages selected"
  _case "count=1: single unit" \
    ui_summary_item_packages "Optional brew packages" 1 "1 selected"
  _case "Large count (42)" \
    ui_summary_item_packages "Optional brew packages" 42 "42 selected"
  _case "Empty status when count>0" \
    ui_summary_item_packages "Optional brew packages" 3 ""
  _case "Negative count" \
    ui_summary_item_packages "Optional brew packages" -2 "negative count"
  _series_end
}

_tsa_col60() {
  local saved="${COLUMNS:-}"
  COLUMNS=60
  ui_timeline_active 1 8 \
    "Install essential development toolchain packages and helpers" 45 '◉' yes
  printf '\n'
  COLUMNS="$saved"
}

_tsa_col40() {
  local saved="${COLUMNS:-}"
  COLUMNS=40
  ui_timeline_active 1 8 \
    "Install essential development toolchain packages and helpers" 45 '◉' yes
  printf '\n'
  COLUMNS="$saved"
}

_tsa_animation() {
  local i marker
  for ((i = 0; i < 20; i++)); do
    ui_timeline_frame marker $((i * ui_timeline_frame_milliseconds))
    ui_timeline_active 1 8 "Install packages" $((i / 4)) "$marker" yes
    sleep 0.125
  done
  printf '\n'
}

run_ui_timeline_active() {
  _series_begin "ui_timeline_active" \
    "marker + progress 01/08 + label + timer; truncation and time format"
  _case "Normal: 01/08, label, timer 00:45" \
    ui_timeline_active 1 8 "Install packages" 45 '◉' yes
  _case "Edge: current==total (08/08)" \
    ui_timeline_active 8 8 "Install packages" 45 '◉' yes
  _case "current>total (09/08): invalid data" \
    ui_timeline_active 9 8 "Install packages" 45 '◉' yes
  _case "Long label at COLUMNS=60 (limit 28 chars)" \
    _tsa_col60
  _case "Long label at COLUMNS=40 (minimum 20 chars)" \
    _tsa_col40
  _case "Timer with hours: 3661s → 01:01:01" \
    ui_timeline_active 1 8 "Install packages" 3661 '●' yes
  _case "Timer at 0s → 00:00" \
    ui_timeline_active 1 8 "Install packages" 0 '●' yes
  _case "Marker animation 20 frames (redraw=yes)" \
    _tsa_animation
  _series_end
}

run_ui_timeline_finished() {
  _series_begin "ui_timeline_finished" \
    "final row: ● success / × failure, label, duration"
  _case "Success (status=0): green ●, 135s → 2m 15s" \
    ui_timeline_finished 0 "git clone" 135
  _case "Failure (status=1): red ×, 45s → 45s" \
    ui_timeline_finished 1 "git clone" 45
  _case "Status 255: should render as failure" \
    ui_timeline_finished 255 "git clone" 45
  _case "Long label: width truncation" \
    ui_timeline_finished 0 "A very long procedure label that certainly exceeds truncation limit" 3661
  _case "Duration 0s → 0s" \
    ui_timeline_finished 0 "install" 0
  _case "Duration 3661s → 1h 01m 01s" \
    ui_timeline_finished 1 "install" 3661
  _case "Empty label" \
    ui_timeline_finished 0 "" 5
  _series_end
}

_tsout_cr() {
  ui_timeline_output $'progress 10%\rprogress 45%\rprogress 100%'
}

_tsout_ansi() {
  ui_timeline_output "$(printf '\033[1;31mred text\033[0m reset')"
}

run_ui_timeline_output() {
  _series_begin "ui_timeline_output" \
    "action output line (│ + text); trimming on last \\r"
  _case "Normal line" \
    ui_timeline_output "++ git clone https://github.com/example/repo --depth 1"
  _case "Line with \\r: only part after last \\r remains" \
    _tsout_cr
  _case "Long line" \
    ui_timeline_output "very long action output line that keeps going and going beyond terminal width border"
  _case "Empty line" \
    ui_timeline_output ""
  _case "Special characters and Cyrillic" \
    ui_timeline_output "Пакет с пробелами & <tags> | pipes, unicode áéîøü"
  _case "ANSI codes in line" \
    _tsout_ansi
  _series_end
}
