# Dotfiles

## Set up a Linux or macOS environment

The setup script installs native and Homebrew packages, configures Zsh, and
applies the repository configuration with GNU Stow. It supports Arch,
Debian/Ubuntu, Fedora, macOS, and supported Linux distributions running in WSL.

### Setup

Run from the repository root

```bash
bash dotfiles-deploy.sh
```

use with presets

```bash
bash dotfiles-deploy.sh --server
bash dotfiles-deploy.sh --desktop
bash dotfiles-deploy.sh --wsl
bash dotfiles-deploy.sh --mac
```

### Presets

| Flag | Mandatory procedures | Optional package lists |
| --- | --- | --- |
| `--server` | Native packages, Zsh as default shell, Homebrew, core CLI tools, dotfiles | Extended Homebrew |
| `--desktop` | Native packages, yay on Arch, Zsh as default shell, Homebrew, core CLI tools, dotfiles | Native desktop packages, Nerd Fonts, extended Homebrew, Flatpak apps |
| `--wsl` | Native packages, yay on Arch, Zsh as default shell, Homebrew, core CLI tools, dotfiles | Extended Homebrew |
| `--mac` | Apple Command Line Tools, Finder preferences, Spaces order, Homebrew, core CLI tools, dotfiles | Nerd Fonts, extended Homebrew, Homebrew casks |

`--server` and `--desktop` require Linux outside WSL, `--wsl` requires WSL,
and `--mac` requires macOS. A mismatched preset exits with an error. Distribution
checks remain in effect; yay is installed only on Arch.
