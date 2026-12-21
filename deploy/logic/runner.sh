#!/usr/bin/env bash

# Runs selected procedure handlers in configured queue order.
runner_run() {
  local -a selected=()
  workflow_selected selected "$1"
  _runner_run_selected "$1" "$2" "$3" "${selected[@]}"
}

# Runs optional procedures after their package managers have been prepared.
runner_run_optionals() {
  local -a selected=()
  workflow_selected_optionals selected "$1"
  _runner_run_selected "$1" "$2" "$3" "${selected[@]}"
}

# Installs only requirements approved for the current selection.
runner_install_native_requirements() {
  local platform="$1" name resolved
  shift
  if ((EUID == 0)); then
    error_report error.root_execution
    return 1
  fi
  for name in "$@"; do
    catalog_native_requirement resolved "$name" "$platform"
    [[ -n "$resolved" ]] || return 2
    executor_install_native_items "$platform" "${resolved%%:*}" "${resolved#*:}" || return
  done
}

# Both scenarios share privilege preparation, finish handlers and failure policy.
_runner_run_selected() {
  local platform="$1"
  local distribution_name="$2"
  local repository_dir="$3"
  local title
  local metadata
  local completion_message
  local procedure_id
  local handler
  local finish_handler
  local label
  local requires_root
  local ready_probe
  local current=0
  shift 3
  local -a selected=("$@")

  if ((EUID == 0)); then
    error_report error.root_execution
    return 1
  fi

  if ((${#selected[@]} == 0)); then
    message_format completion_message status.no_selection
    ui_success "$completion_message"
    return 0
  fi

  message_format title stage.execution.title
  message_format metadata stage.execution.meta \
    "$distribution_name" "${#selected[@]}"
  ui_stage "$title" "$metadata"

  for procedure_id in "${selected[@]}"; do
    ((current += 1))
    catalog_handler handler "$procedure_id"
    catalog_finish_handler finish_handler "$procedure_id"
    catalog_requires_root requires_root "$procedure_id" "$platform"
    catalog_ready_probe ready_probe "$procedure_id"
    if [[ "$requires_root" == yes && -n "$ready_probe" ]] && "$ready_probe" "$platform"; then
      requires_root=no
    fi
    message_format label "procedure.${procedure_id}.label"

    process_run \
      "$handler" "$current" "${#selected[@]}" "$label" \
      "$requires_root" "$platform" "$repository_dir" "$finish_handler" || return
  done

  message_format completion_message status.setup_complete

  ui_success "$completion_message"
}
