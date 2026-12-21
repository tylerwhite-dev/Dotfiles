# Deploy procedure and package selection

Define which procedures the setup questionnaire offers, how named presets select procedures, and which package choices reach installation.

## Standard procedure selection

The standard questionnaire must offer enabled procedures supported by the detected platform in configured queue order. It must ask yes or no for ordinary procedures and use package checklists for selectable procedures. A procedure with a disabled prerequisite must be unavailable. A procedure whose prerequisite was declined must be skipped.

### Decline Homebrew during standard setup

- **GIVEN** a Linux host with the default procedure queue
- **WHEN** the user declines Homebrew
- **THEN** the questionnaire skips Homebrew fonts and extended packages while independently offering Flatpak applications and dotfiles

## Post-install selection

The standard questionnaire must offer the post-install procedure on supported Linux distributions and macOS. It must not be included in the macOS preset or optional-package mode. The dependent `git_lfs_pull` procedure is offered only when `post_install` is available and selected, and is not part of optional-package mode.

### Offer post-install on macOS

- **WHEN** the user runs standard setup on macOS with the default queue
- **THEN** setup offers post-install as a separate yes/no choice
- **AND** offers `git_lfs_pull` after it when post-install is selected

## Named preset selection

Named presets must filter the enabled, platform-supported queue to the procedures for the requested mode. The script must automatically select ordinary procedures in the preset and present package checklists for its selectable procedures.

### Use the default named presets

- **GIVEN** the default procedure queue and a host compatible with the requested preset
- **WHEN** the user opens the questionnaire for that preset
- **THEN** it automatically selects the ordinary procedures and opens the package checklists listed for that preset below

| Preset | Automatically selected | Package checklists in default queue order |
| --- | --- | --- |
| `--minimal` | Native packages, default Zsh shell, Homebrew, dotfiles, post-install, repository Git LFS download | Extended Homebrew packages |
| `--desktop` | Native packages, yay on Arch, default Zsh shell, Homebrew, dotfiles, post-install, repository Git LFS download | Native desktop packages, Homebrew fonts, extended Homebrew packages, Flatpak apps |
| `--wsl` | Native packages, yay on Arch, default Zsh shell, Homebrew, dotfiles, post-install, repository Git LFS download | Extended Homebrew packages |
| `--mac` | Command Line Tools, Metal toolchain, Finder, Spaces, Homebrew, dotfiles | Homebrew fonts, extended Homebrew packages, Homebrew casks |

### Run the WSL preset on Arch

- **GIVEN** Arch on WSL with the default procedure queue
- **WHEN** the user opens the `--wsl` questionnaire
- **THEN** it automatically selects yay and the other ordinary WSL procedures and opens only the extended Homebrew checklist

## Optional-package procedure selection

Optional-package mode must offer only selectable procedures supported by the platform. It must allow the user to select Homebrew packages without selecting a separate Homebrew procedure.

### Compare optional menus on Linux and macOS

- **GIVEN** the default procedure queue
- **WHEN** the user runs `--add-optionals`
- **THEN** Linux offers native desktop packages, Homebrew fonts, extended Homebrew packages and Flatpak apps
- **AND** macOS offers Homebrew fonts, extended Homebrew packages and Homebrew casks

## Initial package checks

The script must initially check installed candidates and any applicable defaults. The native desktop checklist must add preset defaults only under `--desktop`. The extended Homebrew checklist must detect both installed formulae and casks and add the Zsh package defaults when the default Zsh shell procedure is selected. Those Zsh defaults omit `fzf` and `eza` under the minimal preset. Independently of the Zsh selection, the WSL, desktop and macOS presets add the larger CLI set.

### Show desktop defaults on a fresh host

- **GIVEN** the native desktop packages are absent and the user runs `--desktop`
- **WHEN** the native desktop checklist opens
- **THEN** Arch initially checks `firefox`, `alacritty`, `zed`, `dosfstools`, `e2fsprogs`, `btrfs-progs`, `xfsprogs`, `exfatprogs` and `ntfs-3g`
- **AND** Debian initially checks `firefox-esr` and `alacritty`, and Fedora initially checks `firefox` and `alacritty`

### Show Zsh defaults in the extended Homebrew checklist

- **GIVEN** the default Zsh shell procedure is selected and no extended Homebrew candidates are installed
- **WHEN** the extended Homebrew checklist opens
- **THEN** it initially checks `starship`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `pfetch-rs`, `herdr`, `zoxide`, `fzf`, `eza` and `stow`
- **AND** the minimal preset omits `fzf` and `eza` from that list

### Show WSL and desktop defaults in the extended Homebrew checklist

- **GIVEN** the default Zsh shell procedure is selected, no extended Homebrew candidates are installed and the user runs `--wsl` or `--desktop`
- **WHEN** the extended Homebrew checklist opens
- **THEN** it additionally checks `lazygit`, `superfile`, `zip`, `btop`, `jq`, `typioca`, `fresh-editor`, `neovim`, `opencode` and `pi-coding-agent`

### Show macOS defaults in the extended Homebrew checklist

- **GIVEN** no extended Homebrew candidates are installed and the user runs `--mac`
- **WHEN** the extended Homebrew checklist opens
- **THEN** it initially checks `lazygit`, `superfile`, `zip`, `btop`, `jq`, `typioca`, `fresh-editor`, `neovim`, `opencode` and `pi-coding-agent`
- **AND** it does not check the Zsh package defaults because the macOS preset omits that procedure

### Fail to read installed Homebrew casks

- **GIVEN** Homebrew is installed and the formula listing succeeds
- **WHEN** the cask listing fails during collection of extended Homebrew choices
- **THEN** the script reports the failed package probe and stops collection before opening that checklist

## Installation candidates

The script must pass only checked packages that were not detected as installed to a selectable procedure. It must skip that procedure when the resulting list is empty. Unchecking an installed package must leave it installed.

### Keep an installed package checked

- **GIVEN** the extended Homebrew menu shows an installed cask and an uninstalled formula
- **WHEN** the user confirms both checked
- **THEN** the review counts one package to install and the installer receives only the formula
