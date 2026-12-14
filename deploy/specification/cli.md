# Deploy command line

Define how `dotfiles-deploy.sh` accepts arguments, identifies the host and rejects unsupported invocations before asking setup questions.

## Entry point and arguments

The script must run with Bash 5 or newer and locate its deployment files relative to the script. It must accept zero arguments or one supported flag. With no flag it must use the standard questionnaire. Supported flags are `--minimal`, `--desktop`, `--wsl`, `--mac`, `--stow` (alias `-s`), `--add-optionals` (alias `-a`) and `--help` (alias `-h`).

### Run from a different working directory

- **GIVEN** Bash 5 and the path to `dotfiles-deploy.sh`
- **WHEN** the script is invoked by that path from another directory without flags
- **THEN** it loads the repository's deployment configuration and uses standard mode

### Reject incorrect arguments

- **WHEN** the script receives an unrecognized flag or more than one argument, including repeated flags, aliases of the same flag, or a pair containing help
- **THEN** it reports the argument error, exits with status 2 and opens no questionnaire

### Display help without a terminal

- **GIVEN** Bash 5 or newer
- **WHEN** the script receives only `-h` or `--help`
- **THEN** it displays usage and exits with status 0 before the interactive setup checks

### Reject an older Bash

- **WHEN** the script runs under Bash older than 5
- **THEN** it reports the version requirement and exits with status 1 before processing flags

## Direct Stow mode

With `-s` or `--stow`, the script must immediately apply repository dotfiles and platform-specific packages on Linux or macOS, without a questionnaire, terminal or catalog validation, distribution detection, or a Stow availability check. Both forms must have identical behavior and exit status. It must propagate a failed Stow command's status. The dotfiles action's repository marker check and `--adopt` behavior still apply. Other operating systems must be rejected with status 1.

### Apply dotfiles without interactive setup

- **GIVEN** Bash 5 or newer on Linux or macOS and the repository marker exists
- **WHEN** the user invokes setup with either `-s` or `--stow`, including with redirected input or output
- **THEN** setup applies the dotfiles without questions, confirmation, dependency installation or other procedures
- **AND** it does so regardless of whether the dotfiles procedure is enabled in the procedure queue

### Run without Stow available

- **WHEN** `-s` or `--stow` is invoked and Stow cannot be found in PATH
- **THEN** the script attempts the Stow command and exits with its failure status

### Reject combined Stow aliases

- **WHEN** the user invokes setup with both `-s` and `--stow` in either order
- **THEN** the script reports that only one flag is allowed and exits with status 2 before applying dotfiles

## Startup checks

Except in direct Stow mode (`-s` or `--stow`), before opening the questionnaire, the script must require terminal input and output, validate the procedure catalog and identify macOS or an Arch, Debian, Ubuntu or Fedora family Linux system. On Linux it must detect the family using the identifiers in `/etc/os-release`. Unsupported systems and failed startup checks must terminate with status 1.

### Redirected output

- **WHEN** standard setup is invoked with standard output redirected away from a terminal
- **THEN** the script reports that an interactive terminal is required and exits before the questionnaire

### Invalid procedure order

- **GIVEN** an interactive terminal and a catalog that queues a dependent procedure ahead of its prerequisite
- **WHEN** the script starts setup
- **THEN** it reports an invalid configuration before asking any setup questions

## Mode compatibility

The script must accept `--minimal` on supported Linux hosts, `--desktop` on supported Linux hosts outside WSL, `--wsl` on supported Linux hosts in WSL, and `--mac` on macOS. Standard and optional-package modes must accept every supported host. WSL detection must recognize a nonempty `WSL_DISTRO_NAME` or `WSL_INTEROP`, or a kernel release containing `microsoft` without regard to case.

### Run the WSL preset in Debian on WSL

- **GIVEN** a supported Debian environment with WSL detected
- **WHEN** the user invokes setup with `--wsl`
- **THEN** startup accepts the mode and proceeds to the WSL questionnaire

### Run the minimal preset in WSL

- **GIVEN** a supported Linux environment with WSL detected
- **WHEN** the user invokes setup with `--minimal`
- **THEN** startup accepts the mode and proceeds to the questionnaire

### Reject the desktop preset in WSL

- **GIVEN** a supported Linux environment with WSL detected
- **WHEN** the user invokes setup with `--desktop`
- **THEN** the script reports that the mode does not match the host and exits with status 1 before the questionnaire
