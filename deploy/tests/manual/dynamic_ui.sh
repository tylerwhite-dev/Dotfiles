#!/usr/bin/env bash
set -Eeuo pipefail

script_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"

# shellcheck source=../../logic/load.sh
source "${script_root}/logic/load.sh"
# shellcheck source=ui_lib.sh
source "${script_root}/tests/manual/ui_lib.sh"
# shellcheck source=cases_dynamic_ui.sh
source "${script_root}/tests/manual/cases_dynamic_ui.sh"

components=(
  ui_text_input ui_password_input ui_dialog ui_tree
  ui_progress_bar ui_spinner
  ui_select ui_multiselect ui_multiselect_grouped
)
_run_manual_suite "${1:-all}" "DYNAMIC" "${components[@]}"
