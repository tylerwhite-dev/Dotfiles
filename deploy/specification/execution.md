# Deploy execution and failure handling

Define the order and effects of confirmed deployment work, including privilege checks, completion messages and failure handling.

## Root and privilege checks

Interactive setup must reject execution as root. Direct `--stow` (`-s`) mode must run as the invoking user without a root check. Optional-package mode must reject root before collecting answers. Standard and preset modes must reject root before installation. For a selected procedure that needs elevated privileges, setup must prepare sudo before running the procedure unless a ready probe reports that no privileged preparation is needed.

### Start a preset as root

- **GIVEN** a compatible preset is run under root and the user completes its confirmations
- **WHEN** setup reaches installation
- **THEN** it reports the root execution error before installing dependencies or running selected procedures

### Sudo authorization fails

- **GIVEN** a confirmed procedure requires elevated privileges and sudo authorization fails
- **WHEN** setup reaches that procedure
- **THEN** it marks the procedure as failed without running its action

## Dependency and procedure order

Setup must install approved native dependencies before running selected procedures in configured queue order. The native build-tools targets must be `base-devel` on Arch, `build-essential` on Debian and the `development-tools` group on Fedora. A selected yay already available in PATH must contribute no native dependency of its own.

### Install selected procedures in queue order

- **GIVEN** the user confirms native packages, extended Homebrew packages and dotfiles in the default queue with Homebrew selected
- **WHEN** execution starts
- **THEN** setup installs approved dependencies first, then runs native packages, Homebrew, extended Homebrew packages and dotfiles in that order

### Keep an installed yay

- **GIVEN** yay is already in PATH and no other selection requires native build tools
- **WHEN** the user confirms an Arch preset that selects yay
- **THEN** setup neither requests the build-tools dependency on behalf of yay nor rebuilds yay

## Installation of missing yay

On Arch, when yay is selected and missing from PATH, setup must install `go` through pacman with a full system upgrade, obtain the yay source from the AUR, build the package, install the built artifacts with pacman and verify that yay is available in PATH.

### Install yay on Arch in WSL

- **GIVEN** yay is missing, the user starts the Arch `--wsl` preset and approves `base-devel`
- **WHEN** setup reaches the yay procedure after installing approved native dependencies
- **THEN** it installs `go` with `pacman -Syu --needed --noconfirm` and clones the AUR checkout or updates an existing checkout with a fast-forward pull
- **AND** it builds the package, installs the resulting files with `pacman -U` and checks that yay is in PATH

### A built package file is missing

- **GIVEN** the yay build command succeeded but an expected package file is missing
- **WHEN** setup prepares to install the built package
- **THEN** it reports the missing package file and stops without running the package installation or later procedures

## Native package-manager effects

Setup must use pacman on Arch, APT on Debian-family systems and DNF on Fedora. The Arch native install operation must include a package database refresh and full system upgrade. The Debian native install operation must refresh package metadata before installing. The Fedora native install operation must disable `fedora-cisco-openh264` and refresh the cache before the package or group install.

### Install an approved native dependency on Arch

- **GIVEN** setup has approval to install a native dependency on Arch
- **WHEN** it runs the native install
- **THEN** the pacman invocation includes `-Syu --needed --noconfirm`, so the operation also upgrades the system

## Homebrew preparation

Setup must use the configured Homebrew executable when available. For a new Linux installation it must install the Homebrew `ca-certificates` formula. For a new macOS installation it must require working developer tools and administrator access. When optional-package mode has approval to install missing Homebrew on macOS, setup must run the Command Line Tools preparation first if that procedure is enabled. A procedure with a ready probe that reports success skips root preparation before execution.

### Prepare Homebrew for optional casks on macOS

- **GIVEN** Homebrew is missing, the Command Line Tools procedure is enabled, and the user approved a selected optional cask and Homebrew installation
- **WHEN** setup starts execution
- **THEN** setup checks and prepares Command Line Tools before installing Homebrew, then runs the selected cask installer

## Extended Homebrew package installation

The extended package installer must suppress upgrades of installed packages. It must tap and trust `sdkman/tap` before installing a selection that contains `sdkman-cli`, and `SurgeDM/tap` before installing `SurgeDM/tap/surge`. It must tap `rtk-ai/tap` before installing a selection that contains `rtk-ai/tap/rtk`.

### Install sdkman-cli through Homebrew

- **GIVEN** the user confirms a selection containing `sdkman-cli` and any applicable native dependency
- **WHEN** the extended Homebrew package procedure runs
- **THEN** it taps and trusts `sdkman/tap` before installing the selected packages with upgrades suppressed

### Install rtk through Homebrew

- **GIVEN** the user confirms a selection containing `rtk-ai/tap/rtk`
- **WHEN** the extended Homebrew package procedure runs
- **THEN** it taps `rtk-ai/tap` before installing the selected packages with upgrades suppressed

## Extended Homebrew package post-install actions

After a successful extended Homebrew batch installation, setup must run registered post-install actions for packages in that installation selection, in selection order. This applies in every mode that runs the extended Homebrew installer. It must not run actions for packages already detected as installed or for unselected packages.

### Install OpenCode in optional-package mode

- **GIVEN** OpenCode was not detected as installed and the user selects it in `--add-optionals`
- **WHEN** the extended Homebrew batch installation succeeds
- **THEN** setup runs `opencode service set disabled true` as the current user

### OpenCode was already installed

- **GIVEN** OpenCode was detected as installed during the questionnaire
- **WHEN** the extended Homebrew installer runs for other packages
- **THEN** setup does not run the OpenCode post-install action

### Batch installation fails

- **GIVEN** the installation selection contains packages with post-install actions
- **WHEN** the batch installation fails, including after a partial installation
- **THEN** setup runs no package post-install actions and stops with an error

### An action fails

- **GIVEN** the batch installation succeeds and a package action fails
- **WHEN** setup processes the action result
- **THEN** it reports failure and stops without running subsequent actions or procedures or rolling back completed work

## Flatpak installation scope

For selected Flatpak apps, setup must install the Flatpak CLI through the native package manager if missing. It must manage Flathub and install apps in user scope on WSL and in system scope on other supported Linux hosts. It must add a missing Flathub remote or enable a valid disabled one. It must stop when the existing Flathub remote has an unexpected URL or a configured filter. In Fedora system scope it must remove the `fedora` remote when present after preparing Flathub. Root preparation is required only when the Flatpak CLI must be installed or a system-scope remote must be added, enabled or deleted; otherwise setup must not request sudo for authentication or remote changes.

### Install Flatpak apps on WSL

- **GIVEN** the user confirms Flatpak apps in standard or optional-package mode on WSL
- **WHEN** setup prepares Flathub and installs those apps
- **THEN** both operations use the user Flatpak installation
- **AND** setup requests no root privileges when the Flatpak CLI is already installed

### Skip root preparation for configured Flatpak remotes

- **GIVEN** Flatpak is installed, the selected scope is system, Flathub is valid and enabled, and no Fedora remote removal is required
- **WHEN** setup prepares Flatpak and installs the selected apps
- **THEN** setup requests no root privileges and installs apps without `sudo`

### Reject a filtered Flathub remote

- **GIVEN** the selected Flatpak scope has an existing Flathub remote with a filter
- **WHEN** setup prepares Flatpak
- **THEN** it reports a remote configuration error and skips app installation

## Flatpak app installation confirmation

After setup approval and successful Flatpak preparation, setup must install each selected Flatpak app with automatic confirmation of Flatpak's installation prompts. Authentication requests from the system may still require interaction.

### Install a selected app and its runtime

- **GIVEN** setup has been approved and Flatpak preparation succeeded
- **WHEN** a selected app requires a runtime from Flathub
- **THEN** setup invokes Flatpak installation with automatic confirmation for the app and its runtime
- **AND** it does not require the user to confirm Flatpak's installation prompts

## Dotfiles deployment

The dotfiles action must require `configs/.stow-local-ignore`. In interactive setup, it must resolve GNU Stow from PATH or the configured Homebrew directory before execution. In direct mode (`-s` or `--stow`), it must invoke `stow` through PATH without checking availability first. Both modes must apply the `configs` package from the repository root first, then the platform-specific Zsh package from `configs/` to the current user's home directory. The common package must mirror home-directory paths, include `.common.zshrc` and wallpapers under `Pictures/`, and exclude the nested Zsh packages through its local ignore rules. Each Stow invocation must use `--no-folding`, `--override='.*'` and `--adopt`; the latter handles conflicting regular files. Setup must not automatically restore adopted repository files or migrate links created before the move to `configs/`.

### Apply dotfiles on macOS

- **GIVEN** a valid repository and an available GNU Stow executable
- **WHEN** setup runs the confirmed dotfiles procedure on macOS
- **THEN** it applies the `configs` package and `zsh_mac` to the user's home directory in that order

### Apply dotfiles directly on Linux

- **GIVEN** the repository marker exists and `stow` is available in PATH
- **WHEN** the user invokes setup with `-s` or `--stow` on Linux
- **THEN** setup applies the `configs` package and `zsh_linux` to the user's home directory in that order
- **AND** it uses `--no-folding`, `--override` and `--adopt` for each invocation
- **AND** a failed invocation stops the remaining Stow commands and returns its status

### Adopt an existing Niri configuration

- **GIVEN** an existing regular Niri configuration conflicts with the `configs` package
- **WHEN** setup applies dotfiles
- **THEN** Stow adopts the existing file into the package and creates a link to it in the home directory
- **AND** setup leaves the adopted content in the repository for the user to review or restore manually

## Post-install Git LFS configuration

The post-install procedure must run Git LFS installation in global scope for the current user without modifying repository hooks. In the default queue it must run after dotfiles when both are selected. It must report failure if Git LFS cannot be found or its command fails.

### Configure Git LFS after dotfiles

- **GIVEN** dotfiles and post-install are selected and Git LFS is available
- **WHEN** setup executes the default queue
- **THEN** it applies dotfiles before running `git-lfs install` without sudo

### Git LFS is unavailable

- **GIVEN** post-install is selected and Git LFS is unavailable in PATH and the configured Homebrew bin directory
- **WHEN** setup runs post-install
- **THEN** it reports the missing command and stops the procedure

### Existing repository objects

- **WHEN** post-install configures Git LFS
- **THEN** it does not fetch or check out LFS objects in the existing repository

## Repository Git LFS download

The `git_lfs_pull` procedure must require `post_install` and run after it in the default queue. It must resolve Git LFS from PATH or the configured Homebrew bin directory and inspect the repository passed to the action. When the repository has no LFS files or every tracked LFS file already has a full object, it must succeed without running `git lfs pull`. When any tracked file is an LFS pointer, it must run `git lfs pull` in the repository directory and stop with an error if inspection or download fails. It must not run `git lfs install` or change repository hooks.

### Download missing repository objects

- **GIVEN** the repository has an LFS-tracked file whose worktree content is an LFS pointer
- **WHEN** `git_lfs_pull` runs
- **THEN** it runs `git lfs pull` from the repository directory
- **AND** it reports an error if the download fails

### Repository is not using Git LFS

- **GIVEN** the repository has no LFS-tracked files
- **WHEN** `git_lfs_pull` runs
- **THEN** it succeeds without running `git lfs pull`

### Repository objects are already loaded

- **GIVEN** every LFS-tracked file has a full local object
- **WHEN** `git_lfs_pull` runs
- **THEN** it succeeds without running `git lfs pull`

### Git LFS cannot inspect the repository

- **GIVEN** the `git lfs ls-files` inspection fails
- **WHEN** `git_lfs_pull` runs
- **THEN** it reports an error and does not run `git lfs pull`

## Linux login shell configuration

The default Zsh shell procedure must inspect the resolved user's login shell. When it is already `/bin/zsh`, setup must not prepare root privileges or run `chsh`. Otherwise it must change the login shell to `/bin/zsh` only after validating the account, checking for `chsh` and verifying that `/bin/zsh` is executable.

### Login shell is already Zsh

- **GIVEN** the resolved user's login shell is `/bin/zsh`
- **WHEN** setup runs the default Zsh shell procedure
- **THEN** it succeeds without requesting sudo or running `chsh`

### Handle missing Zsh

- **GIVEN** the user selects the default Zsh shell procedure and `/bin/zsh` is missing
- **WHEN** setup runs that procedure
- **THEN** it reports the missing executable and stops before changing the login shell

## macOS Metal toolchain

The Metal procedure must require Xcode at `/Applications/Xcode.app/Contents/Developer`. When Xcode is absent, it must report the missing installation and stop before running any command. With Xcode present, it must switch the developer directory, accept the Xcode license, run first-launch tasks, download `MetalToolchain` and verify the Metal compiler. It must inspect the system developer-directory selection independently of an inherited `DEVELOPER_DIR` and explicitly use the required Xcode for Metal checks and installation, including privileged commands, without changing the caller's environment. When the selected Xcode already provides the working Metal compiler, it must report readiness without modifying the developer directory or running installation commands.

### Xcode is missing

- **GIVEN** `/Applications/Xcode.app/Contents/Developer` is absent
- **WHEN** the user runs the Metal procedure
- **THEN** setup reports that Xcode is required and changes nothing

### Metal is already installed

- **GIVEN** the active developer directory is Xcode and `xcrun -f metal` and `xcrun -sdk macosx metal --version` succeed
- **WHEN** the user runs the Metal procedure
- **THEN** setup reports that the Metal toolchain is ready, runs no installation commands and does not request administrator privileges

### Set up the Metal toolchain

- **GIVEN** Xcode is installed at `/Applications/Xcode.app`
- **WHEN** the user runs the Metal procedure
- **THEN** setup runs `xcode-select --switch`, `xcodebuild -license`, `xcodebuild -runFirstLaunch`, `xcodebuild -downloadComponent MetalToolchain`, `xcrun -f metal` and `xcrun -sdk macosx metal --version`
- **AND** any failed step stops the remaining steps

## macOS preferences

The Finder procedure must show filename extensions and the path bar, put folders first, search the current folder and open new windows in Home. The Spaces procedure must disable rearrangement by most recent use.

### Apply the macOS preference procedures

- **GIVEN** Finder and Dock are running and the user confirms both preference procedures
- **WHEN** the procedures complete successfully
- **THEN** the requested Finder settings are applied and Finder restarts
- **AND** automatic rearrangement of Spaces is disabled and Dock restarts

## Procedure completion and failures

Setup must run a procedure's terminal-facing final step only after its main action succeeds. If privilege preparation, a dependency installation, the main action or its final step fails, setup must stop without running later procedures or rolling back completed work.

### A Flatpak installation fails after preparation

- **GIVEN** Flatpak preparation succeeds and dotfiles are queued after Flatpak
- **WHEN** the terminal-facing Flatpak install fails
- **THEN** setup marks the Flatpak procedure failed and terminates without applying dotfiles or undoing earlier changes

## Successful execution output

Successful execution must display elapsed time measured from the end of confirmations. It must report completion after successfully running a nonempty queue. When execution starts with an empty queue, it must report that no procedures were selected.

### Complete a nonempty queue

- **GIVEN** at least one procedure is selected
- **WHEN** the approved native dependencies and every selected procedure succeed
- **THEN** setup prints "Setup completed successfully." and elapsed execution time, excluding time spent answering questions

### Start execution with no selected procedures

- **GIVEN** a non-root user reaches standard-mode review with no selected procedures
- **WHEN** the user selects Start execution
- **THEN** setup prints "No procedures were selected. Nothing to do." and elapsed execution time, then exits with status 0
