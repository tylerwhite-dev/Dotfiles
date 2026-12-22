#!/usr/bin/env bash

message_define error.macos_metal_xcode_missing \
  "Xcode is not installed at /Applications/Xcode.app. Install Xcode before setting up the Metal toolchain."

message_define status.macos_metal_ready "Metal toolchain is ready."

# Checks the Xcode installation required by the Metal toolchain steps.
_macos_metal_xcode_available() {
  [[ -d /Applications/Xcode.app/Contents/Developer ]]
}

# Reports whether the selected Xcode and its Metal compiler already work.
_macos_metal_installed() {
  (
    local developer_dir
    # Inspect the system selection without inheriting a per-shell override.
    unset DEVELOPER_DIR
    developer_dir="$(xcode-select -p 2>/dev/null)" || return 1
    [[ "$developer_dir" == /Applications/Xcode.app/Contents/Developer ]] || return 1
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
    xcrun -f metal >/dev/null 2>&1 || return 1
    xcrun -sdk macosx metal --version >/dev/null 2>&1
  )
}

# Validates Xcode and switches the active developer directory when needed.
action_prepare_macos_metal() {
  if ! _macos_metal_xcode_available; then
    error_report error.macos_metal_xcode_missing
    return 1
  fi

  if _macos_metal_installed; then
    return 0
  fi

  executor_require xcode-select || return
  executor_require xcodebuild || return
  executor_require xcrun || return

  executor_run_as_root xcode-select --switch \
    /Applications/Xcode.app/Contents/Developer
}

# Accepts the license, prepares Xcode, downloads Metal and verifies the compiler.
action_install_macos_metal() {
  if _macos_metal_installed; then
    status_report status.macos_metal_ready
    return 0
  fi

  local developer_dir=/Applications/Xcode.app/Contents/Developer
  executor_run_as_root env DEVELOPER_DIR="$developer_dir" xcodebuild -license || return
  executor_run_as_root env DEVELOPER_DIR="$developer_dir" xcodebuild -runFirstLaunch || return
  executor_run env DEVELOPER_DIR="$developer_dir" xcodebuild -downloadComponent MetalToolchain || return
  executor_run env DEVELOPER_DIR="$developer_dir" xcrun -f metal || return
  executor_run env DEVELOPER_DIR="$developer_dir" xcrun -sdk macosx metal --version || return
  status_report status.macos_metal_ready
}

procedure_define macos_metal
procedure_handler macos_metal action_prepare_macos_metal
procedure_finish_handler macos_metal action_install_macos_metal
procedure_platforms macos_metal macos
procedure_requires_root macos_metal macos
procedure_ready_probe macos_metal _macos_metal_installed
message_define procedure.macos_metal.question "Set up the Xcode Metal toolchain?"
message_define procedure.macos_metal.label "Set up the Xcode Metal toolchain"
message_define procedure.macos_metal.description \
  "Requires Xcode at /Applications/Xcode.app. Switches the active developer directory, accepts the Xcode license, runs first-launch tasks, downloads MetalToolchain and verifies the Metal compiler. Skipped when the selected Xcode already provides the Metal compiler."
