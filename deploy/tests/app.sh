#!/usr/bin/env bash
set -Eeuo pipefail

script_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "${script_root}/logic/load.sh"

# All system-changing and environment operations below are test doubles.
ui_is_interactive() { return "${interactive_status:-0}"; }
environment_is_wsl() { [[ "${test_wsl:-0}" == 1 ]]; }
catalog_validate() { return "${validation_status:-0}"; }
environment_detect() {
  printf -v "$1" '%s' "${test_platform:-fedora}"
  printf -v "$2" '%s' "${test_platform:-Fedora}"
  return "${environment_status:-0}"
}
message_format() { printf -v "$1" '%s' "$2"; }
ui_success() { events+=("$1"); }
ui_notice() { events+=("$1"); }
ui_ansi_palette() { :; }
error_report() { events+=("$1"); }
status_report() { events+=("$1"); }
runner_run() { events+=(run); return "${runner_status:-0}"; }
runner_install_native_requirements() { return "${requirements_status:-0}"; }
_app_print_elapsed_time() { events+=(elapsed); }
questionnaire_collect() { events+=(collect); return "${collect_status:-0}"; }
questionnaire_confirm() {
  printf -v "$1" '%s' "${answers[answer_index]}"
  ((answer_index+=1))
  return "${confirm_status:-0}"
}
executor_brew_bin() { printf '%s\n' "${brew_path:-/bin/bash}"; }
ui_select() { printf -v "$1" '%s' "${brew_choice:-0}"; return "${input_status:-0}"; }
action_install_homebrew() { events+=(brew-install); return "${brew_status:-0}"; }
questionnaire_collect_optionals() {
  events+=(optional-collect)
  workflow_reset
  local procedure
  for procedure in "${optional_ids[@]}"; do workflow_select "$procedure" yes; done
  return "${optional_status:-0}"
}
runner_run_optionals() { events+=(optional-run); return "${install_status:-0}"; }
action_prepare_macos_command_line_tools() { events+=(clt-check); }
action_install_macos_command_line_tools() { events+=(clt-install); return "${clt_status:-0}"; }

run_app() {
  actual=0
  setup_run || actual=$?
  [[ "$actual" == "$1" ]] || { printf 'App status: expected %s, got %s\n' "$1" "$actual" >&2; exit 1; }
}
assert_events() {
  [[ "${events[*]}" == "$1" ]] || { printf 'App events: %s\n' "${events[*]}" >&2; exit 1; }
}

SETUP_MODE=standard
events=() answers=(restart start) answer_index=0
run_app 0
assert_events 'status.distribution_detected collect collect status.settings_confirmed run elapsed'

(
  events=() answers=(exit) answer_index=0
  run_app 0
  assert_events 'status.distribution_detected collect status.exited'
)
(
  events=() collect_status=7
  run_app 7
  assert_events 'status.distribution_detected collect'
)
(
  events=() answers=(start) answer_index=0 confirm_status=130
  run_app 130
  assert_events 'status.distribution_detected collect'
)
(
  events=() answers=(start) answer_index=0 runner_status=9
  run_app 9
  assert_events 'status.distribution_detected collect status.settings_confirmed run'
)
(
  events=() answers=(start start) answer_index=0 requirement_asks=0
  questionnaire_confirm_requirements() {
    ((requirement_asks+=1))
    if ((requirement_asks == 1)); then return 2; fi
  }
  run_app 0
  assert_events 'status.distribution_detected collect status.settings_confirmed run elapsed'
)
# Exercise the real dependency prompt and refusal menu, including interruption.
for refusal_choice in 0 1 2 interrupted; do
  (
    workflow_reset
    workflow_select yay yes
    yay_is_installed() { return 1; }
    approved_requirements=(previous_approval)
    prompt_index=0
    ui_select() {
      ((prompt_index+=1))
      if ((prompt_index == 1)); then
        printf -v "$1" '%s' 1
      elif [[ "$refusal_choice" == interrupted ]]; then
        return 130
      else
        printf -v "$1" '%s' "$refusal_choice"
      fi
    }
    actual=0
    questionnaire_confirm_requirements approved_requirements arch all || actual=$?
    if [[ "$refusal_choice" == interrupted ]]; then
      [[ "$actual" == 1 ]]
    else
      [[ "$actual" == "$((refusal_choice + 2))" ]]
    fi
    [[ "${#approved_requirements[@]}" == 0 && "$prompt_index" == 2 ]]
    workflow_selection yay_selection yay
    [[ "$yay_selection" == yes ]]
  )
done
# Restart and exit are explicit outcomes rather than automatic recollection.
for refusal_status in 3 4; do
  (
    events=() answers=(start start) answer_index=0 requirement_asks=0
    questionnaire_confirm_requirements() {
      ((requirement_asks+=1))
      if ((requirement_asks == 1)); then return "$refusal_status"; fi
    }
    run_app 0
    if ((refusal_status == 3)); then
      assert_events 'status.distribution_detected collect collect status.settings_confirmed run elapsed'
    else
      assert_events 'status.distribution_detected collect status.exited'
    fi
  )
done
(
  events=() answers=(start) answer_index=0 requirements_status=8
  run_app 8
  assert_events 'status.distribution_detected collect status.settings_confirmed'
)
(
  events=() interactive_status=1
  run_app 1
  assert_events error.interactive_required
)
(
  events=() validation_status=1
  run_app 1
  assert_events error.config_invalid
)
(
  events=() environment_status=1
  run_app 1
  assert_events error.distribution_unsupported
)
# Scenario flags retain confirmation and require a matching environment.
for mode in minimal desktop wsl mac; do
  (
    events=() SETUP_MODE="$mode" answers=(start) answer_index=0
    test_platform=fedora test_wsl=0
    if [[ "$mode" == mac ]]; then test_platform=macos; fi
    if [[ "$mode" == wsl ]]; then test_wsl=1; fi
    run_app 0
    assert_events 'status.distribution_detected collect status.settings_confirmed run elapsed'
  )
  (
    events=() SETUP_MODE="$mode" answers=(exit) answer_index=0
    test_platform=fedora test_wsl=0
    if [[ "$mode" == mac ]]; then test_platform=macos; fi
    if [[ "$mode" == wsl ]]; then test_wsl=1; fi
    run_app 0
    assert_events 'status.distribution_detected collect status.exited'
  )
  (
    events=() SETUP_MODE="$mode" interactive_status=1
    run_app 1
    assert_events error.interactive_required
  )
done

(
  events=() SETUP_MODE=minimal test_platform=fedora test_wsl=1 answers=(start) answer_index=0
  run_app 0
  assert_events 'status.distribution_detected collect status.settings_confirmed run elapsed'
)
(
  events=() SETUP_MODE=mac test_platform=fedora
  run_app 1
  assert_events error.scenario_mismatch
)
(
  events=() SETUP_MODE=minimal test_platform=macos
  run_app 1
  assert_events error.scenario_mismatch
)
(
  events=() SETUP_MODE=wsl test_platform=fedora test_wsl=0
  run_app 1
  assert_events error.scenario_mismatch
)

if ((EUID == 0)); then
  events=() SETUP_MODE=optionals
  run_app 1
  assert_events 'status.distribution_detected error.root_execution'
else
  for refusal_status in 2 3 4; do
    (
      events=() SETUP_MODE=optionals optional_ids=(homebrew_extended)
      answers=(start start) answer_index=0 requirement_asks=0
      questionnaire_confirm_requirements() {
        ((requirement_asks+=1))
        if ((requirement_asks == 1)); then return "$refusal_status"; fi
      }
      run_app 0
      case "$refusal_status" in
        2) assert_events 'status.distribution_detected optional-collect status.settings_confirmed optional-run elapsed' ;;
        3) assert_events 'status.distribution_detected optional-collect optional-collect status.settings_confirmed optional-run elapsed' ;;
        4) assert_events 'status.distribution_detected optional-collect status.exited' ;;
      esac
    )
  done

  (
    # A new optional consumer gets Homebrew preparation from its declaration.
    procedure_define brew_fixture
    procedure_platforms brew_fixture fedora
    procedure_selectable brew_fixture
    procedure_requires brew_fixture homebrew
    procedure_order homebrew brew_fixture
    events=() SETUP_MODE=optionals optional_ids=(brew_fixture) brew_path=/missing/brew answers=(start) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed status.optionals_brew_prepare brew-install optional-run elapsed'
  )
  (
    # Existing Homebrew opens the lists without asking to install it.
    events=() SETUP_MODE=optionals optional_ids=(homebrew_extended) input_status=130 answers=(start) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed optional-run elapsed'
  )
  (
    # Empty choices do not prepare Homebrew.
    events=() SETUP_MODE=optionals optional_ids=() brew_path=/missing/brew
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.optionals_none'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(homebrew_extended) answers=(start) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed optional-run elapsed'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=()
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.optionals_none'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(homebrew_extended) brew_path=/missing/brew answers=(start) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed status.optionals_brew_prepare brew-install optional-run elapsed'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(homebrew_extended) brew_path=/missing/brew brew_choice=1 answers=(start exit) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect optional-collect status.exited'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(homebrew_extended) brew_path=/missing/brew input_status=130 answers=(start) answer_index=0
    run_app 1
    assert_events 'status.distribution_detected optional-collect error.input_interrupted'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(homebrew_extended) brew_path=/missing/brew brew_status=6 answers=(start) answer_index=0
    run_app 6
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed status.optionals_brew_prepare brew-install'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=() optional_status=5
    run_app 5
    assert_events 'status.distribution_detected optional-collect'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(flatpak_apps) install_status=8 answers=(start) answer_index=0
    run_app 8
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed optional-run'
  )
  (
    # Flatpak-only selection does not prepare Homebrew.
    events=() SETUP_MODE=optionals optional_ids=(flatpak_apps) brew_path=/missing/brew answers=(start) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed optional-run elapsed'
  )
  (
    # Native desktop alone does not prepare Homebrew or base native packages.
    events=() SETUP_MODE=optionals test_platform=arch optional_ids=(native_desktop) brew_path=/missing/brew answers=(start) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed optional-run elapsed'
  )
  (
    # Exit after review makes no changes.
    events=() SETUP_MODE=optionals optional_ids=(homebrew_extended) brew_path=/missing/brew answers=(exit) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.exited'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(flatpak_apps) brew_path=/missing/brew answers=(restart start) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect optional-collect status.settings_confirmed optional-run elapsed'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(homebrew_casks) test_platform=macos brew_path=/missing/brew answers=(start) answer_index=0
    run_app 0
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed status.optionals_brew_prepare clt-check clt-install brew-install optional-run elapsed'
  )
  (
    events=() SETUP_MODE=optionals optional_ids=(homebrew_casks) test_platform=macos brew_path=/missing/brew clt_status=9 answers=(start) answer_index=0
    run_app 9
    assert_events 'status.distribution_detected optional-collect status.settings_confirmed status.optionals_brew_prepare clt-check clt-install'
  )
fi
printf 'Application scenario validation passed.\n'
