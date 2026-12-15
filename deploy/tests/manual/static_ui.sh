#!/usr/bin/env bash
set -Eeuo pipefail

script_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"

# shellcheck source=../../ui/ui.sh
source "${script_root}/ui/ui.sh"
# shellcheck source=ui_lib.sh
source "${script_root}/tests/manual/ui_lib.sh"
# shellcheck source=cases_static_ui.sh
source "${script_root}/tests/manual/cases_static_ui.sh"

components=(
  ui_header ui_divider ui_description ui_stage
  ui_table ui_panel ui_progress_bar ui_spinner
  ui_summary_item ui_summary_item_packages
  ui_timeline_active ui_timeline_finished ui_timeline_output
)
_run_manual_suite "${1:-all}" "STATIC" "${components[@]}"
