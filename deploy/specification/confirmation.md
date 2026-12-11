# Deploy review and confirmation

Define what setup may do before installation and how review, dependency prompts, restart, cancellation and interrupted input affect the run.

## Review before changes

Interactive setup must collect choices and probe installed packages before making installation changes. It must then display the procedure selections and the counts of packages to install, and offer Start, Restart and Exit. Optional-package mode must finish successfully without review when there are no new packages to install. Direct Stow mode (`-s` or `--stow`) bypasses the questionnaire and review as specified in [CLI](cli.md).

### Exit from review

- **GIVEN** the review shows queued package installations and configuration changes
- **WHEN** the user selects Exit
- **THEN** setup exits successfully without installing packages or applying configuration changes

### Restart a named preset

- **GIVEN** the user changed package selections for a named preset
- **WHEN** the user selects Restart
- **THEN** setup starts the questionnaire again with selections recomputed from the preset, installed packages and current defaults

### Choose no new optional packages

- **WHEN** every optional checklist is confirmed with only installed packages checked or with nothing checked
- **THEN** setup reports "No optional packages were selected. Nothing to do." and exits with status 0 before review
- **AND** it neither prepares package managers nor displays elapsed execution time

## Native dependency approval

After Start, setup must prompt once per distinct applicable native dependency declared by selected procedures or packages. If the user declines a dependency, setup must discard approvals from that round and offer return to review with selections preserved, restart, or exit. Installation must begin only after the applicable confirmations succeed.

### Approve a shared build dependency once

- **GIVEN** an Arch setup that selects a missing yay and the `sdkman-cli` package
- **WHEN** the user starts from review
- **THEN** setup asks once to install `base-devel`

### Decline a dependency and go back to review

- **GIVEN** the user confirmed Start
- **WHEN** the user declines a native dependency and chooses to return to review
- **THEN** the procedure and package choices are still present
- **AND** no dependency has been installed and the next Start asks for approvals again

## Missing Homebrew approval in optional mode

Optional-package setup must ask for approval to install Homebrew if a selected procedure depends on Homebrew and the configured executable is missing. Declining must restart the questionnaire. Selecting only native desktop packages or Flatpak apps must require no Homebrew approval.

### Decline Homebrew installation

- **GIVEN** Homebrew is missing and an extended Homebrew package was selected in optional mode
- **WHEN** the user declines Homebrew after review and native dependency confirmation
- **THEN** setup restarts the optional questionnaire before making installation changes

## Unreadable prompt response

Setup must report interrupted input and exit with status 1 when a questionnaire, review or dependency confirmation prompt returns a read failure.

### Reach end of input at the review prompt

- **GIVEN** setup is waiting for Start, Restart or Exit
- **WHEN** the prompt reaches end of input before receiving a response
- **THEN** setup reports interrupted input and exits with status 1 before entering the execution stage

## Signals during package selection

When a package checklist has opened the alternate terminal screen, setup must restore the normal screen and cursor before exiting with status 130 on SIGINT or 143 on SIGTERM.

### Cancel an open package checklist

- **GIVEN** a package checklist is open on the alternate terminal screen
- **WHEN** the user presses Ctrl+C
- **THEN** setup restores the normal screen and cursor, and exits with status 130 before applying any selections

### Terminate an open package checklist

- **GIVEN** a package checklist is open on the alternate terminal screen
- **WHEN** the setup process receives SIGTERM
- **THEN** it restores the normal screen and cursor, and exits with status 143 before applying any selections
