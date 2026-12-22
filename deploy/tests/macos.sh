#!/usr/bin/env bash
set -Eeuo pipefail

script_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "${script_root}/logic/load.sh"

# All system-changing commands are replaced; these checks can run off macOS.
events=()
status_report() { events+=("$1"); }
error_report() { events+=("$1"); }
executor_require() { return 0; }
executor_run() {
  events+=("$*")
  if [[ "$1" == xcode-select ]]; then return "$request_status"; fi
  return 0
}

# Readiness preserves the selected Xcode/CLT and rejects an unusable compiler.
xcode-select() { [[ "$*" == -p ]]; return "$selection_status"; }
xcrun() { [[ "$*" == 'clang --version' ]]; return "$compiler_status"; }
for selection_status in 0 1; do
  for compiler_status in 0 1; do
    actual=0
    executor_macos_developer_tools_ready || actual=$?
    if ((selection_status == 0 && compiler_status == 0)); then
      [[ "$actual" == 0 ]]
    else
      [[ "$actual" != 0 ]]
    fi
  done
done

# A working toolchain must skip the system installer and read no input.
selection_status=0 compiler_status=0 request_status=0 events=()
action_install_macos_command_line_tools macos '' </dev/null
[[ "${events[*]}" == status.macos_clt_ready ]]

# Installer errors must retain their status and never wait for confirmation.
selection_status=1 request_status=7 events=() actual=0
action_install_macos_command_line_tools macos '' </dev/null || actual=$?
[[ "$actual" == 7 && "${events[*]}" == 'xcode-select --install' ]]

# Enter is only a trigger to verify; it cannot make incomplete tools succeed.
request_status=0 events=() actual=0
action_install_macos_command_line_tools macos '' <<< '' || actual=$?
[[ "$actual" == 1 && "${events[-1]}" == error.macos_clt_missing ]]

# EOF is not success and the message must not claim no changes were applied.
events=() actual=0
action_install_macos_command_line_tools macos '' </dev/null || actual=$?
[[ "$actual" == 130 && "${events[-1]}" == error.macos_clt_wait_interrupted ]]

# Only actual toolchain readiness after the dialog can complete installation.
checks=0
executor_macos_developer_tools_ready() { ((checks+=1)); ((checks > 1)); }
events=()
action_install_macos_command_line_tools macos '' <<< ''
[[ "$checks" == 2 && "${events[-1]}" == status.macos_clt_ready ]]

# The Metal procedure requires Xcode and stops before any change when absent.
metal_ready=0
catalog_ready_probe metal_ready_probe macos_metal
[[ "$metal_ready_probe" == _macos_metal_installed ]]
xcode-select() {
  case "$*" in
    -p)
      if [[ "$metal_ready" == 1 ]]; then
        printf '/Applications/Xcode.app/Contents/Developer\n'
      fi
      return 0 ;;
  esac
  return 1
}
xcrun() { [[ "$metal_ready" == 1 ]]; }

_macos_metal_xcode_available() { return 1; }
events=() actual=0
action_prepare_macos_metal macos '' || actual=$?
[[ "$actual" == 1 && "${events[*]}" == error.macos_metal_xcode_missing ]]

# With Xcode present it switches the active developer directory as root.
_macos_metal_xcode_available() { return 0; }
executor_run_as_root() { events+=("root:$*"); }
executor_run() { events+=("run:$*"); }
events=()
action_prepare_macos_metal macos ''
[[ "${events[*]}" == 'root:xcode-select --switch /Applications/Xcode.app/Contents/Developer' ]]

# An installed Metal toolchain skips preparation, installation and verification.
metal_ready=1
executor_run() { return 77; }
events=()
action_prepare_macos_metal macos ''
action_install_macos_metal macos ''
[[ "${events[*]}" == status.macos_metal_ready ]]

# Readiness also requires the selected Xcode directory and both Metal probes.
metal_ready=0
if _macos_metal_installed; then exit 1; fi
metal_ready=1
xcode-select() { printf '/Library/Developer/CommandLineTools\n'; }
if _macos_metal_installed; then exit 1; fi
xcode-select() { printf '/Applications/Xcode.app/Contents/Developer\n'; }
xcrun() { [[ "$*" == '-f metal' ]]; }
if _macos_metal_installed; then exit 1; fi
xcrun() { [[ "$*" == '-sdk macosx metal --version' ]]; }
if _macos_metal_installed; then exit 1; fi
xcrun() { [[ "$metal_ready" == 1 ]]; }

# The finish handler accepts the license, prepares Xcode, downloads and verifies Metal.
metal_ready=0
metal_env='env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer'
executor_run() { events+=("run:$*"); }
events=()
action_install_macos_metal macos ''
[[ "${events[*]}" == "root:$metal_env xcodebuild -license root:$metal_env xcodebuild -runFirstLaunch run:$metal_env xcodebuild -downloadComponent MetalToolchain run:$metal_env xcrun -f metal run:$metal_env xcrun -sdk macosx metal --version status.macos_metal_ready" ]]

# A failed download stops before verification and completion.
executor_run() {
  events+=("run:$*")
  [[ "$*" == "$metal_env xcodebuild -downloadComponent MetalToolchain" ]] && return 9
  return 0
}
events=() actual=0
action_install_macos_metal macos '' || actual=$?
[[ "$actual" == 9 && "${events[*]}" == "root:$metal_env xcodebuild -license root:$metal_env xcodebuild -runFirstLaunch run:$metal_env xcodebuild -downloadComponent MetalToolchain" ]]

# A caller's developer-directory override must not redirect Metal or hide the
# system selection. Real env processes also exercise the boundary after sudo.
(
  fixture_dir="$(mktemp -d)"
  trap 'rm -rf -- "$fixture_dir"' EXIT
  export METAL_FIXTURE_CALLS="${fixture_dir}/calls"
  export METAL_FIXTURE_READY="${fixture_dir}/ready"
  cat > "${fixture_dir}/xcodebuild" <<'MOCK'
#!/usr/bin/env bash
[[ "$DEVELOPER_DIR" == /Applications/Xcode.app/Contents/Developer ]] || exit 41
printf '%s\n' "$*" >> "$METAL_FIXTURE_CALLS"
if [[ "$1" == -downloadComponent ]]; then touch "$METAL_FIXTURE_READY"; fi
MOCK
  cat > "${fixture_dir}/xcrun" <<'MOCK'
#!/usr/bin/env bash
[[ "$DEVELOPER_DIR" == /Applications/Xcode.app/Contents/Developer ]] || exit 42
[[ -f "$METAL_FIXTURE_READY" ]]
MOCK
  chmod +x "${fixture_dir}/xcodebuild" "${fixture_dir}/xcrun"
  export PATH="${fixture_dir}:$PATH"
  unset -f xcrun
  xcode-select() { printf '%s\n' "${DEVELOPER_DIR:-$fixture_selection}"; }
  executor_run() { "$@"; }
  executor_run_as_root() {
    if [[ "$1" == xcode-select ]]; then
      fixture_selection="$3"
    else
      env -u DEVELOPER_DIR "$@"
    fi
  }
  for inherited_dir in /Library/Developer/CommandLineTools \
    /Applications/Xcode-beta.app/Contents/Developer \
    /Applications/Xcode.app/Contents/Developer; do
    export DEVELOPER_DIR="$inherited_dir"
    fixture_selection=/Library/Developer/CommandLineTools
    # Even a working compiler must not hide a different system selection.
    touch "$METAL_FIXTURE_READY"
    if _macos_metal_installed; then exit 1; fi
    rm -f "$METAL_FIXTURE_READY"
    action_prepare_macos_metal macos ''
    [[ "$fixture_selection" == /Applications/Xcode.app/Contents/Developer ]]
    : > "$METAL_FIXTURE_CALLS"
    action_install_macos_metal macos ''
    [[ "$(cat "$METAL_FIXTURE_CALLS")" == $'-license\n-runFirstLaunch\n-downloadComponent MetalToolchain' ]]
    _macos_metal_installed
    [[ "$DEVELOPER_DIR" == "$inherited_dir" ]]
    : > "$METAL_FIXTURE_CALLS"
    action_prepare_macos_metal macos ''
    action_install_macos_metal macos ''
    [[ ! -s "$METAL_FIXTURE_CALLS" && "$DEVELOPER_DIR" == "$inherited_dir" ]]
  done
)

# A ready probe suppresses root preparation only when Metal is already installed.
ui_stage() { :; }
ui_success() { :; }
process_run() { events+=("root:$5"); }
workflow_reset
workflow_select macos_metal yes
metal_ready=1
events=()
runner_run macos macOS ''
[[ "${events[*]}" == root:no ]]
metal_ready=0
events=()
runner_run macos macOS ''
[[ "${events[*]}" == root:yes ]]

# The CLT finish handler must run with direct input; Linux remains unchanged.
catalog_finish_handler finish_handler macos_command_line_tools
[[ "$finish_handler" == action_install_macos_command_line_tools ]]
catalog_finish_handler metal_finish_handler macos_metal
[[ "$metal_finish_handler" == action_install_macos_metal ]]
catalog_requires_root metal_root macos_metal macos
[[ "$metal_root" == yes ]]
workflow_reset
for procedure in macos_command_line_tools macos_metal macos_finder macos_spaces homebrew; do
  workflow_select "$procedure" yes
done
workflow_selected selected macos
[[ "${selected[*]}" == 'macos_command_line_tools macos_metal macos_finder macos_spaces homebrew' ]]
workflow_selected selected fedora
[[ "${selected[*]}" == homebrew ]]

# No preference operation may touch the status bar, shortcuts or other keys.
declare -A preferences=(
  ['com.apple.finder/ShowStatusBar']=existing-status-bar
  ['com.apple.symbolichotkeys/AppleSymbolicHotKeys']=existing-shortcuts
  ['com.apple.dock/autohide']=existing-dock-setting
)
executor_run() {
  if [[ "$1" == defaults ]]; then
    [[ "$2" == write ]]
    preferences["$3/$4"]="$6"
  else
    events+=("$*")
  fi
}
pgrep() { return 1; }
action_configure_macos_finder macos ''
action_configure_macos_spaces macos ''
[[ "${preferences[com.apple.finder/ShowStatusBar]}" == existing-status-bar ]]
[[ "${preferences[com.apple.symbolichotkeys/AppleSymbolicHotKeys]}" == existing-shortcuts ]]
[[ "${preferences[com.apple.dock/autohide]}" == existing-dock-setting ]]
[[ "${preferences[com.apple.finder/NewWindowTarget]}" == PfHm ]]
[[ "${preferences[com.apple.dock/mru-spaces]}" == false ]]

# Restarts must be scoped to the current user and the requested app only.
pgrep() { [[ "$*" == "-u $(id -u) -x Finder" ]]; }
events=()
executor_restart_macos_app Finder
[[ "${events[*]}" == "killall -u $(id -un) Finder" ]]
actual=0
executor_restart_macos_app unrelated || actual=$?
[[ "$actual" == 2 ]]

# A clean macOS Homebrew path must stop before download if tools are missing.
OSTYPE=darwin
executor_macos_developer_tools_ready() { return 1; }
events=() actual=0
action_install_homebrew_binary || actual=$?
[[ "$actual" == 1 && "${events[*]}" == error.macos_clt_missing ]]

# Missing sudo credentials must be prepared before any installer download.
executor_macos_developer_tools_ready() { return 0; }
sudo() { return "$sudo_status"; }
executor_prepare_privilege() { events+=(prepare-privilege); return "$privilege_status"; }
executor_temp_file() { return 6; }
sudo_status=1 privilege_status=4 events=() actual=0
action_install_homebrew_binary || actual=$?
[[ "$actual" == 4 && "${events[*]}" == 'status.homebrew_admin_prompt prepare-privilege' ]]
privilege_status=0 events=() actual=0
action_install_homebrew_binary || actual=$?
[[ "$actual" == 6 && "${events[*]}" == 'status.homebrew_admin_prompt prepare-privilege' ]]
sudo_status=0 events=() actual=0
action_install_homebrew_binary || actual=$?
[[ "$actual" == 6 && "${#events[@]}" == 0 ]]

printf 'macOS procedure validation passed.\n'
