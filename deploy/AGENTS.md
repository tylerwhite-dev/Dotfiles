# Script setup guide

This directory contains the interactive Linux and macOS setup program for the Dotfiles repository. The [scenario map](specification/scenarios.md) provides platform and workflow navigation. The documents in [specification/](specification/scenarios.md) define deployment behavior; feature files and configuration declare the current packages, procedures and ordering. Keep the relevant descriptions and navigation links current when behavior changes. This file documents implementation contracts.

The script requires bash 5 or newer. macOS ships bash 3.2 in `/bin/bash`, so run it on macOS with a Homebrew bash, for example `/opt/homebrew/bin/bash dotfiles-deploy.sh`; the entry point prints this instruction when an older bash is used.

## Entry point and runtime flow

Run the script from any directory:

```bash
bash /path/to/Dotfiles/dotfiles-deploy.sh
```

The executable entry point at the repository root resolves to this `deploy/` directory, `dotfiles-deploy.sh` loads `logic/load.sh`, parses CLI flags with `flags_parse`, and calls `setup_run`.

The application flow is:

1. `flags_parse` records the requested mode in `SETUP_MODE`. Preset membership is declared in `config/scenarios.sh`.
2. In `--stow` mode, `setup_run` directly applies dotfiles. Other modes check terminal interactivity, validate the catalog, detect the platform, check mode compatibility, and dispatch to the application flow.
3. `questionnaire_collect` and `questionnaire_collect_optionals` populate workflow state. Installed-package probes may read system state; collection must not change the system. `questionnaire_confirm` and `questionnaire_confirm_requirements` handle review and dependency approval.
4. `runner_install_native_requirements` installs approved dependencies; `runner_run` or `runner_run_optionals` dispatches selected procedures in queue order.
5. `process_run` adds privilege preparation, timeline rendering, output capture, and final status handling around each action.
6. `_app_print_elapsed_time` reports the duration measured from the execution confirmation, not from script startup.

`action_apply_dotfiles` in `config/features/dotfiles.sh` checks `configs/.stow-local-ignore`, applies the repository's `configs` package, then applies the platform-specific Zsh package from `configs/`. The common package mirrors the home directory and its local ignore file excludes those nested packages. Every invocation uses `--no-folding`, `--override='.*'` and `--adopt`; a failed invocation stops the sequence.

## Directory layout

| Path | Responsibility |
| --- | --- |
| `dotfiles-deploy.sh` | Thin executable entry point at the repository root. |
| `config/settings.sh` | Retry counts, retry delay, and the Homebrew path. |
| `config/scenarios.sh` | Procedure membership for named presets. |
| `config/requirements.sh` | Native targets for named package and procedure requirements. |
| `config/package-requirements.sh` | Native requirements assigned to packages. |
| `config/package-post-install.sh` | Commands assigned to packages after installation. |
| `config/messages.sh` | Shared message templates, labels, and stage text. |
| `config/procedure-order.sh` | Enabled procedure IDs in questionnaire and execution order. |
| `config/features/*.sh` | One file per procedure: packages, categories, texts, handlers, and declarations. |
| `logic/load.sh` | Loads interfaces, implementations, declarations, actions, and the application in dependency order. |
| `logic/catalog.sh` | Stores and validates procedure and package declarations. |
| `logic/messages.sh` | Message-template registry and formatter. |
| `logic/flags.sh` | CLI parsing for scenario flags, `-s`/`--stow`, `-a`/`--add-optionals`, and `-h`/`--help`. |
| `logic/environment.sh` | Linux and macOS system detection. |
| `logic/workflow.sh` | In-memory yes/no selections and dependency filtering. |
| `logic/questionnaire.sh` | Business flow for questions, summary, and final action choice. |
| `logic/process.sh` | Runs one action with plain or animated output and records its status. |
| `logic/runner.sh` | Orchestrates the selected procedures in catalog order. |
| `logic/executor.sh` | Command, privilege, retry, download, temporary-file, and Homebrew helpers. |
| `logic/errors.sh` | Converts message keys into error and status output through the UI. |
| `logic/app.sh` | Top-level application lifecycle and elapsed-time reporting. |
| `ui/theme.sh` | Color variables, timeline frames, and animation interval. |
| `ui/terminal.sh` | Terminal capability checks and low-level text output. |
| `ui/screen.sh` | Alternate screen, terminal geometry and signal cleanup. |
| `ui/primitives.sh` | Header, divider and description lines. |
| `ui/input.sh` | Visible and hidden line input. |
| `ui/progress.sh` | Inline progress bars and spinner frames. |
| `ui/table.sh` | Column sizing and tabular output. |
| `ui/panel.sh` | Bordered multiline text. |
| `ui/menu.sh` | Single-choice menu rendering and arrow-key input. |
| `ui/dialog.sh` | Modal panel and action selection. |
| `ui/tree.sh` | Expandable hierarchy and index selection. |
| `ui/multiselect.sh` | Temporary-screen checkbox menus, columns, and selection input. |
| `ui/stage.sh` | Stage headings and review rows. |
| `ui/timeline.sh` | Active, finished, and captured-output timeline rows. |
| `ui/ui.sh` | UI entry point that sources the UI modules. |
| `tests/*.sh` | Shell checks for declarations, workflow rules, UI output, and layer rules. |
| `specification/scenarios.md` | Platform and workflow map linking specifications and declarations. |

## Domain entities

### Procedure

A procedure is the unit shown in the questionnaire and executed by the runner. The catalog stores its `id`, action handler name, supported platforms, optional procedure requirement, root requirement, and package-group references. Its question, label, and description live in the message registry under `procedure.<id>.question`, `procedure.<id>.label`, and `procedure.<id>.description`.

Declare a procedure in its own `config/features/name.sh` file with this order:

```bash
procedure_define example
procedure_handler example action_run_example
procedure_platforms example arch debian fedora macos
procedure_requires example other_procedure
procedure_requires_root example arch debian fedora
procedure_packages example native example_packages
```

Only the first three declarations are required. The procedure ID must be a lowercase identifier. Requirements may be declared in any feature loading order. When both IDs are queued, the requirement must precede its dependant in `config/procedure-order.sh`. Omitted requirements disable their dependants; unselected requirements skip dependants in the standard execution flow. `procedure_requires_root` lists the platforms that need root privileges; a procedure whose platforms are not listed runs without sudo. `procedure_ready_probe` registers a read-only check receiving the current platform; when it succeeds, the runner skips root preparation and the workflow skips that procedure's native requirements. `procedure_finish_handler` is optional. It runs only after the main handler succeeds, with direct terminal output so interactive prompts remain visible.

### Package group

`package_group` stores a whitespace-separated list under a `source:group` key. `native:arch`, `native:debian`, and `native:fedora` are platform-specific groups. `@distribution` in a procedure package reference resolves to the current platform. `catalog_packages` expands one procedure's references into an array for an action.

`procedure_packages_for_platform <procedure> <platform> <source> <group> ...` adds references for one supported platform after the shared references. Declare platforms first. Platform references are validated and participate in package requirements, flat package lists, and grouped menu rows like shared references.

### Package category

`package_category` names an ordered set of package groups under a `source:category` key and gives it a display label. A procedure may reference a category instead of a group, and the questionnaire then renders a grouped checkbox list:

```bash
package_category brew extended "Dev tools" extended_dev_tools extended_terminal
procedure_packages homebrew_extended brew extended
```

Every member group must already be declared and must not be empty, because a group row with no items would render as a row the cursor can reach but Space cannot act on. A member must also be a group, not another category, and a category name may not collide with a group name.

`catalog_package_rows` prepares presentation data as two parallel arrays: display rows and row kinds, where `g` is a group row that owns the following `i` item rows. `catalog_packages` still returns the flat package list, and the item rows always match it in order, so grouping is a presentation concern only. References that are plain groups appear under a fallback group labeled by the `package_category_other` message. A procedure with no category references produces a plain item list with no group rows. Loose groups remain in declaration order: adjacent loose groups share one fallback heading, and a category ends that run. A later loose group starts a new fallback heading.

Neither function de-duplicates: referencing the same group twice lists its packages twice. Keep a procedure's references disjoint.

### Native requirements

`requirement_define <name> <platform> <package|group> <target>` maps a named requirement to a native package or package-manager group. Shared mappings live in `config/requirements.sh`. `package_requires <source> <package_id> <name>...` attaches requirements to a selectable package; `procedure_needs <procedure_id> <name>...` attaches them to a procedure. An absent platform mapping means no native installation on that platform. The workflow collects requirements only from selected consumers and de-duplicates by name. `questionnaire_confirm_requirements` collects approvals; `runner_install_native_requirements` consumes them before procedure execution. See `config/requirements.sh` and `config/package-requirements.sh` for platform targets and consumers, and the [confirmation specification](specification/confirmation.md) for refusal behavior.

### Package post-install action

`package_post_install <source> <package_id> <command> [argument ...]` registers one command for a package in `config/package-post-install.sh`, for example:

```bash
package_post_install brew opencode opencode service set disabled true
```

The package must exist for that source; duplicate or invalid declarations fail catalog validation. `catalog_package_post_install <array> <source> <package_id>` returns the command and arguments as an array, or an empty array. Arguments retain their boundaries; shell syntax is not evaluated. After a successful batch, the extended Homebrew installer resolves each command through PATH or Homebrew and executes it without sudo in selection order. Failure stops the procedure. Already detected packages are excluded from the installation selection.

### Package alias

`package_alias <source> <package_id> <label>` declares an optional display name in a feature file. Aliases are scoped by source and ID; duplicate declarations are rejected. Labels must be nonblank single-line text without tabs, and may contain spaces. Different IDs may share a label. Without an alias the ID is displayed. Aliases affect presentation only: selection, presets, workflow and installation continue to use IDs.

`catalog_package_rows rows kinds procedure platform [source] [labels]` keeps value rows unchanged and optionally fills a separate parallel label array, including unchanged category headings. Pass an empty source to include all sources while requesting labels. Output arrays must have distinct names.

### Installed-package probe

`procedure_installed_probe` registers a feature function that reports which of a procedure's packages are already installed. The probe is declared next to the procedure and is validated by `catalog_validate`: its name must be a plain identifier and the function must exist. `catalog_installed_probe` reads the registered probe back for a procedure.

A probe receives the caller-owned result array name first and the candidate packages after it, and fills the array with the subset that is installed. The contract is `probe <result_array_name> <package>...`; an empty result means nothing is installed. `workflow_installed_packages` calls the probe of a procedure and returns the installed subset of the given packages. Only checked packages that were not detected as installed enter the installation selection. Missing Homebrew is a successful empty probe result. Other probe failures propagate through the workflow, discard partial results, and stop the questionnaire with an error before opening the checkbox list or running procedures. Homebrew diagnostics remain on stderr.

### Message template

`message_define` registers immutable text by key. `message_format` expands a template with `printf` arguments into a caller-provided variable. Configuration owns wording; logic chooses keys; UI only prints already-rendered text.

### Workflow selection

`_WORKFLOW_SELECTIONS` maps procedure IDs to `yes` or `no`. The questionnaire resets it before each pass. `workflow_available` filters by platform, while `workflow_selected` also requires a positive selection and a selected procedure requirement.

A procedure marked with `procedure_selectable` records its per-package choices in `_WORKFLOW_PACKAGE_SELECTIONS`. `workflow_select_packages` stores them and `workflow_selected_packages` reads them back into an array. An action for a selectable procedure must call `workflow_selected_packages` instead of `catalog_packages` to install only the chosen packages. The questionnaire asks for those packages with `ui_multiselect_grouped`, passing a caller-owned text array prepared by `questionnaire_multiselect_texts`. It returns the checked item rows only; group rows are never part of the result. The grouped menu has no global `All` row. The checkbox menu uses a temporary screen and restores the previous terminal view after confirmation. The questionnaire passes the packages that are installed already as a preset list, so they start checked. It excludes detected packages from the installation selection and review count. A preset package that is not part of the list is ignored. A procedure without an installed-package probe starts with an empty selection. Feature-specific declarations live in `config/features/`; the [scenario map](specification/scenarios.md) links to the selection and execution specifications.

### Command execution

`executor_run` prints and executes commands. `executor_resolve_command` finds commands in PATH or the configured Homebrew bin directory, including before shell startup files are loaded. `executor_temp_file` creates a temporary file. Add shared command behavior to `logic/executor.sh`, not to individual actions.

### Process and timeline

`process_run` is the seam around one procedure action. It prepares sudo when the procedure requires root and announces a password prompt when authentication is needed. It then uses plain output for non-interactive execution and a coprocess plus `ui_timeline_*` for interactive execution. An optional finish handler runs in the parent process after the coprocess ends. A successful process ends with `●`; a failure ends with `×`.

### Reusable UI components

Source `ui/ui.sh` once. Text comes from callers. Layout measures Bash characters, so wide and combining characters can affect alignment.

- `ui_header title`, `ui_divider [width]` (default 48), and `ui_description text` each print one line. `ui_stage title metadata` adds surrounding blank lines.
- `ui_text_input result prompt` and `ui_password_input result prompt` read one line including leading and trailing spaces. Interactive password input prints one star per character. Backspace removes the last character, Ctrl+U clears the line and Ctrl+D cancels. Redirected input or output disables the mask. Password entry suppresses echo and xtrace. Callers must avoid logging the result.
- `ui_progress_bar current total [width]` draws a bar (default 20) and percent. Use decimal integers with 0 <= current <= total and positive total. Widths for bars and dividers range from 1 to 9999.
- `ui_spinner elapsed_ms` prints one frame. `ui_spinner_frame result elapsed_ms` returns the symbol shared with the timeline. Both inline indicators leave redraw timing, cursor movement and final newline to the caller.
- `ui_table headers_name cell...` takes an indexed array of headings followed by complete rows in column order. Cells are single-line plain text.
- `ui_panel title body` clips multiline text to fit the terminal width. `ui_dialog result title body option...` adds an up/down action list with the first option focused. Enter returns the zero-based option index.
- `ui_tree result labels_name depths_name` accepts parallel dense indexed arrays in preorder. Depth starts at zero and increases by at most one per row. Branches start closed. Up/down navigate, right expands or enters, left collapses or visits the parent, and Space toggles a branch. Enter returns the original zero-based array index, including for branches.
- Input, dialog and tree write a plain scalar only on confirmation. EOF returns 130, as does Esc in dialog and tree. Invalid arguments return 2, except repeated tree role names return 1. Only one alternate screen can be active across dialog, tree and checkbox menus.

## Layer rules

- `config/features/*.sh` owns one procedure per file, including package groups, categories, messages and handler functions. Top-level code only calls declaration interfaces and defines functions; it must not execute system commands, check system state or call UI/workflow/executor functions. Files load automatically in C lexicographic order, independently of execution. `config/procedure-order.sh` sets enabled IDs and execution order. Omitted IDs and their dependants are unavailable in all workflow modes. Unknown IDs, duplicates and prerequisites queued after dependants are rejected. An empty queue is valid. All loaded feature definitions remain validated.
- Shared `config/settings.sh` and `config/messages.sh` declare only common settings and messages. `config/requirements.sh` declares shared native requirements; `config/package-requirements.sh` and `config/package-post-install.sh` declare package requirements and post-install commands. A category label belongs next to its package category in the owning feature file.
- `ui/` renders values passed by callers. It must not know procedure IDs, package groups, workflow state, executors, or message keys. `catalog_package_rows` returns display rows and row kinds as parallel arrays; this is the catalog's presentation projection. The UI interprets the kinds without learning package sources, procedure IDs, or workflow state.
- `logic/` owns ordering, validation, selection, environment, and process behavior. It may call catalog, message, UI, and executor interfaces.
- Handler functions in feature files own system changes. Actions receive `(platform, repository_dir)`, use catalog/executor helpers, and return a shell status. They do not format messages or render UI directly.
- Feature files own procedure text, category labels and feature-specific error/status text. Shared messages stay in `config/messages.sh`. Errors in actions should use `error_report <message-key>`.
- UI output variables and named inputs must be direct identifiers, not nameref aliases. The `__ui_` prefix is reserved for UI implementation variables. Catalog/workflow internals similarly use function-specific prefixes; callers must not use those internal names as outputs.
- Checkbox array roles must have different names. `ui_multiselect` takes `(result_name, prompt, texts_name, item...)`; `ui_multiselect_grouped` takes `(result_name, prompt, texts_name, rows_name, kinds_name)` and an optional sixth `preset_name` with the packages that start checked. An optional seventh `labels_name` supplies a dense indexed array parallel to rows. Rendering and width measurement use labels; presets and returned choices use row values. To supply labels without presets, pass an empty indexed preset array. All array role names must be distinct. The preset array is an indexed array whose values match item rows; its name must differ from the other roles.
- `texts_name` is an associative array with `all_label`, `status_format`, `navigation_hint`, and `resize_notice`. The status format receives four integers: first visible column, last visible column, total columns, selected item count. Configuration escapes conversions as `%%d` so `message_format` leaves `%d` for the widget. UI never reads message keys.
- Invalid checkbox input is rejected before opening the screen. Aliased role names return 1; empty lists, invalid names/types/rows return 2. A preset list must be an indexed array of a valid name, and its values must differ from the other role names. Row arrays are dense indexed arrays of equal length, with g/i kinds and at least one item per heading. Outputs change only after confirmation. EOF returns 130; INT/TERM restore the screen and terminate with 130/143.
- Only one alternate screen may be active. Reopening returns 2 without changing traps. Existing EXIT cleanup is preserved. Shared `_ui_*` terminal helpers are an internal support interface for widgets; other private helpers remain local to their module.
- Checkbox layout is cached within `_ui_ms_run` until terminal dimensions change. Cursor moves within the viewport repaint only the old and new physical rows. Opening, resize, viewport shifts and checkbox toggles redraw the full frame. Frame capture owns one subshell; cell formatting must not create more. Keyboard events are processed individually in order, without flushing repeats. Grouped checkbox columns have a one-character separator; flat checkbox columns retain two. Measurement and row rendering must use the same separator width.
- Single-choice menus repaint only the old and new option rows after navigation. The terminal cursor returns below the menu after each update. A width change redraws all options using the existing truncation rules.
- Workflow stores package names as whitespace-separated text, so package names must not contain whitespace. Repeated names are preserved.

Keep interfaces narrow. Add a new procedure in one `config/features/` file, with its declarations, messages, packages and handlers. Then add its ID to `config/procedure-order.sh`. Do not edit logic or UI for a new procedure. Use the procedure ID in new handler, group and message names to avoid collisions in the shared namespace. Extend a procedure by editing its handler steps in that same file.

## Function map

The source comments give the local contract for every function. The main interfaces are grouped below for quick navigation.

- Catalog: `package_group`, `package_category`, `package_alias`, `requirement_define`, `package_requires`, `procedure_needs`, `catalog_native_requirement`, `procedure_define`, `procedure_handler`, `procedure_finish_handler`, `procedure_platforms`, `procedure_requires`, `procedure_requires_root`, `procedure_selectable`, `procedure_installed_probe`, `procedure_packages`, `procedure_packages_for_platform`, `procedure_order`, `catalog_procedure_ids`, `catalog_is_enabled`, `catalog_handler`, `catalog_finish_handler`, `catalog_requirement`, `catalog_requires_root`, `catalog_is_selectable`, `catalog_is_available`, `catalog_packages`, `catalog_package_rows`, `catalog_installed_probe`, and `catalog_validate`.
- Messages: `message_define`, `message_format`, `message_exists`.
- Flags: `flags_parse`.
- Workflow: `workflow_reset`, `workflow_select`, `workflow_selection`, `workflow_requirement_is_selected`, `workflow_available`, `workflow_selected`, `workflow_available_optionals`, `workflow_selected_optionals`, `workflow_select_packages`, `workflow_selected_packages`, and `workflow_installed_packages`, `workflow_native_requirements`.
- Questionnaire and application: `questionnaire_collect`, `questionnaire_confirm`, `questionnaire_confirm_requirements`, `questionnaire_multiselect_texts`, `runner_run`, `runner_run_optionals`, `runner_install_native_requirements`, `process_run`, and `setup_run`.
- Execution: `executor_install_native_items`, `executor_run`, `executor_require`, `executor_resolve_command`, `executor_run_as_root`, `executor_retry`, `executor_retry_as_root`, `executor_prepare_privilege`, `executor_download`, `executor_temp_file`, `executor_brew`, `executor_brew_bin`, `executor_brew_installed`, `executor_macos_developer_tools_ready`, and `executor_restart_macos_app`.
- UI: `ui_select`, `ui_multiselect`, `ui_multiselect_grouped`, `ui_stage`, `ui_summary_item`, `ui_summary_item_packages`, `ui_detail`, `ui_command`, `ui_success`, `ui_heading_line`, `ui_timeline_active`, `ui_timeline_output`, `ui_timeline_finished`, and `ui_ansi_palette`.
- Actions: `action_install_native_packages`, `action_install_homebrew`, `action_install_flatpak_binary`, `action_prepare_flatpak`, `action_install_flatpak_apps`, `action_install_homebrew_binary`, `action_install_homebrew_extended`, `action_prepare_homebrew_casks`, `action_install_homebrew_casks`, `action_set_zsh_default`, `action_prepare_macos_command_line_tools`, `action_install_macos_command_line_tools`, `action_configure_macos_finder`, `action_configure_macos_spaces`, `action_prepare_macos_metal`, `action_install_macos_metal`, `action_apply_dotfiles`, `action_post_install`, `action_git_lfs_pull`, `action_install_yay`, and `action_install_yay_package`.

Private helpers start with `_` and stay within their module unless an internal support interface or a public interface is intentionally introduced. Tests may exercise internal helpers to check their contracts.

## Validation

The suite requires bash 5 and runs from the repository root. On macOS install Homebrew bash first (`brew install bash`) and run it with `/opt/homebrew/bin/bash`:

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
bash deploy/tests/zsh.sh
bash deploy/tests/git_lfs_pull.sh
bash deploy/tests/macos.sh
bash deploy/tests/flatpak.sh
bash deploy/tests/optionals.sh
bash deploy/tests/native_desktop.sh
```

Use `bash -n` for syntax-only checks. Do not run `dotfiles-deploy.sh` without an explicit choice and confirmation. Real actions can install packages, change the login shell, download Homebrew, build `yay`, or create Stow links.
