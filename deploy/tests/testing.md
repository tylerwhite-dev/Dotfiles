# UI manual tests

For real Debian WSL installation checks, follow the [Linux checklist](linux.md).

## Automated tests (non-interactive)

The suite requires bash 5. Run from the repository root. On macOS install
Homebrew bash first (`brew install bash`) and run with
`/opt/homebrew/bin/bash`:

```bash
bash deploy/tests/config_validation.sh
bash deploy/tests/flags.sh
bash deploy/tests/scenarios.sh
bash deploy/tests/features.sh
bash deploy/tests/procedure_order.sh
bash deploy/tests/workflow.sh
bash deploy/tests/homebrew.sh
bash deploy/tests/ui.sh
bash deploy/tests/widgets.sh
bash deploy/tests/layer_dependencies.sh
bash deploy/tests/app.sh
bash deploy/tests/process.sh
bash deploy/tests/macos.sh
bash deploy/tests/flatpak.sh
bash deploy/tests/optionals.sh
bash deploy/tests/native_desktop.sh
bash deploy/tests/zsh.sh
bash deploy/tests/git_lfs_pull.sh
```

Run all non-interactive scripts in separate Bash processes from the repository root.
The loop stops at the first failure and skips the interactive scripts in `manual/`.

```bash
(for test_file in deploy/tests/*.sh; do
  printf 'Running %s\n' "$test_file"
  bash "$test_file" </dev/null || exit 1
done)
```

| Script | What it verifies |
| --- | --- |
| `flags.sh` | CLI argument parsing and invalid flag combinations. |
| `scenarios.sh` | Host detection with substitute probes, scenario compatibility, presets and selection reset. |
| `widgets.sh` | Input privacy, partial reads, inline indicators, formatted text, tree and dialog navigation, screen ownership and trap restoration. |
| `zsh.sh` | Zsh login-shell setup, already-Zsh skip and root-preparation policy. |
| `git_lfs_pull.sh` | Mocked Git LFS repository inspection and pull behavior: missing command, no LFS files, loaded objects, missing objects, inspection failure and pull failure. |
| `config_validation.sh` | Procedure and package catalog declarations are valid, including macOS cask categories, grouped row output, installed-package probes, and declaration errors. |
| `features.sh` | Feature discovery and explicit queue activation, packages, selection, main/finish handlers, installed-package probes, caller trap preservation, and configuration load failures in a temporary copy. |
| `procedure_order.sh` | Queue order, disabled procedures and dependants, selection and optional filtering, empty queues, invalid queue entries, stale selection cleanup, and omitted CLT preparation. |
| `workflow.sh` | Selection reset, platform and dependency filtering, merged package presets, defaults/probe failures with cleared outputs, stable native requirement order and deduplication, and cask command handoff. |
| `homebrew.sh` | Installed-package probes with a mock Homebrew executable, missing Homebrew, empty results, command failures and diagnostics, and install policy passed through the real executor. |
| `flatpak.sh` | Mocked Flatpak installation, Flathub validation, Fedora remote removal, app commands with automatic confirmation, root-preparation probe, and failures. |
| `optionals.sh` | All optional lists per platform, installed-package presets, collection failure before list display, and shared runner finish-handler dispatch. |
| `native_desktop.sh` | Linux categories and package membership, platform references, mode filtering, editable defaults, installed-package detection failures and selected native installation with substituted commands. |
| `ui.sh` | UI output functions: detail text, single-choice menu, checkbox menu, stage headings, timeline rows. |
| `layer_dependencies.sh` | Layering rules — config/UI/logic must not depend on forbidden modules. |
| `app.sh` | Application scenarios with substituted environment, UI and actions; no installation commands run. |
| `process.sh` | Completion statuses, parent-shell finish handlers, privilege preparation, animated stream output, timeouts and partial lines at EOF. |
| `macos.sh` | Mocked CLT readiness/installation, Metal toolchain preparation and verification with inherited developer-directory overrides and a simulated sudo environment reset, platform filtering, preservation of unrelated preferences and current-user app restarts. No macOS installation or preference commands run. |

## Manual UI tests (interactive)

Require a real terminal (TTY). Each case renders the component, then you rate it:

`[y] pass  [n] fail  [s] skip  [q] quit` — an empty Enter counts as `y`.

The tests are split into two parts: static elements (rendered output only) and
dynamic elements (keyboard interaction and live redraw). For a second pass
without theme colors, prefix either command with `NO_COLOR=1`.

### Part 1 — static: `static_ui.sh`

Static elements only draw output and never interact with the user.

```bash
bash deploy/tests/manual/static_ui.sh              # run all static tests
bash deploy/tests/manual/static_ui.sh ui_stage     # run one component
bash deploy/tests/manual/static_ui.sh --list       # list available components
```

| Component | What it checks |
| --- | --- |
| `ui_header` | Short heading and Cyrillic text with a literal percent sign. |
| `ui_divider` | Lines of 48, 12 and 1 characters. |
| `ui_description` | Muted metadata, a Windows path and literal format characters. |
| `ui_table` | Package status rows, a missing source, Cyrillic labels, percentages and headers alone. |
| `ui_panel` | Wide title, multiline body with a blank row and clipping at the right edge. |
| `ui_progress_bar` | Empty, one-third and complete bars at two widths. |
| `ui_spinner` | Theme frames and a four-symbol cycle with the first symbol repeated. |
| `ui_stage` | Stage heading, separator, metadata; empty and long values. |
| `ui_summary_item` | Summary row: ●/○ symbol, color, yes/no label. |
| `ui_summary_item_packages` | Package summary row: count `>0` vs `=0`, status. |
| `ui_timeline_active` | Active row: marker + `01/08` progress + label + timer; truncation and time format. |
| `ui_timeline_finished` | Final row: ● success / × failure, label, duration. |
| `ui_timeline_output` | Action output line (`│` + text); trimming on last `\r`. |

### Part 2 — dynamic: `dynamic_ui.sh`

Input and selection cases give exact instructions before each exercise.
Progress and spinner cases animate automatically. Rate each case after it finishes.
A mismatched input or selection in the new exercises records a failure immediately.

```bash
bash deploy/tests/manual/dynamic_ui.sh             # run all dynamic tests
bash deploy/tests/manual/dynamic_ui.sh ui_select   # run one component
bash deploy/tests/manual/dynamic_ui.sh ui_tree     # exercise navigation and scrolling
bash deploy/tests/manual/dynamic_ui.sh ui_spinner  # watch two animation cycles
bash deploy/tests/manual/dynamic_ui.sh --list      # list available components
```

| Component | What it checks |
| --- | --- |
| `ui_text_input` | Enter `Пакет 50%`, then `demo\tools` with a space on each side, then a blank line. Check the brackets. |
| `ui_password_input` | Type `Demo-42!` (eight stars), then `Я7` and Backspace (one star), then a blank line (no stars). Check normal echo at the rating prompt. Use dummy values only. |
| `ui_dialog` | Preview (0), Apply later (1), wrap to Cancel (2), and dismiss with Esc (130). No action runs. |
| `ui_tree` | Navigate a seven-node tree, reopen branches, scroll 60 rows in a window under 30 lines high, and cancel. Check original indices. |
| `ui_progress_bar` | A single line grows from 0% to 100% in 5% steps. |
| `ui_spinner` | Theme and ASCII cycles keep the label steady and clear the line before printing Done. |
| `ui_select` | Single-choice menu: keyboard navigation, default highlight, detail text, the yes/no questionnaire question (2 options), many options, exit codes. |
| `ui_multiselect` | Checkbox list: Space toggle, All shortcut, count line, resulting selection, duplicates, exit codes. |
| `ui_multiselect_grouped` | Grouped checkbox list: temporary screen, bounded columns, repeated group headings, `[-]` partial state, Space on a group header, no global All row, the real `homebrew_extended` catalog, and the optional preset list that starts packages marked. |

Note: the questionnaire's yes/no questions are not a separate element — they
are `ui_select` with two options (`Yes`/`No`), covered in the `ui_select` suite.

Read the task before pressing Enter to open a checkbox, dialog or tree screen.
For cancellation, press Esc once and wait for the rating prompt before typing
again. The terminal uses an Esc prefix for arrow keys. A successful cancellation
shows status 130 and an unchanged result. Empty-list rejection cases skip the
temporary screen.

## Animated process contract (real TTY)

Checkbox navigation also needs a visual check in a real terminal: hold Up/Down,
release, switch direction, then press Space and Enter. Confirm that only one
focus marker remains, All and category checkboxes update, and resize redraws
the viewport on the next key. The automated UI suite checks cached layout,
partial-row repaint coordinates, input ordering and cell subshell depth.
Grouped checkbox columns use one separator character. Flat checkbox lists share
the optimized renderer and retain their two-character separator. Single-choice
menus update only the old and new focus rows; check wraparound and long labels
as well as ordinary Up/Down navigation in a real terminal.

For a repeatable navigation timing check, run this from the repository root
in Bash 5 before and after a rendering change on the same machine:

```bash
(
  source deploy/logic/load.sh
  rows=(); kinds=(); selected=()
  declare -A texts=()
  catalog_package_rows rows kinds homebrew_extended fedora
  questionnaire_multiselect_texts texts
  keys=''
  for ((i=0; i<20; i++)); do keys+=$'\033[B'; done
  export LINES=28 COLUMNS=120
  TIMEFORMAT='20 arrows plus Enter: %3R seconds'
  time ui_multiselect_grouped selected Prompt texts rows kinds <<< "$keys" >/dev/null
)
```

This measures script processing with redirected output. It does not measure
terminal painting or physical key-repeat latency, and is not a timing assertion
for the automated suite. The original Git Bash measurement was 14.819 seconds.

```bash
bash deploy/tests/manual/process.sh
bash deploy/tests/manual/ui_contracts.sh
```

`process.sh` runs fixture handlers only. Checks success/failure propagation and that the finish
handler runs in the parent shell with direct terminal input/output. Also checks
that closing captured output does not disable parent stderr. No installation
or privilege operations run. Run the dynamic UI cases in a TTY as well, including
resize, narrow columns, Enter and interruptions. Caller-owned checkbox text is now
passed explicitly; `checkbox_texts` is prepared in the manual fixture file.

`ui_contracts.sh` uses scripted keys with real terminal dimensions. It temporarily
resizes the TTY, restoring its dimensions on exit, and checks single/checkbox
selection, hidden columns, resize on the next key, EOF and INT/TERM cleanup.

Scenario checks cover strict host matching, mandatory selections, platform filtering, optional lists, restarts, and planned core package presets.
