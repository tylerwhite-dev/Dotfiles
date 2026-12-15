# Dotfiles

## Set up a Linux or macOS environment

The setup script installs native and Homebrew packages, configures Zsh, and applies the repository configuration with GNU Stow. It supports Arch, Debian/Ubuntu, Fedora, macOS, and supported Linux distributions running in WSL.

### Configuration layout

`configs/` contains the common files in their home-directory layout, such as `configs/.config/` for `~/.config/`, `configs/.pi/` for `~/.pi/`, and `configs/Pictures/` for `~/Pictures/`. The common Zsh file is `configs/.common.zshrc`. Stow applies `configs` first, then the platform-specific `zsh_linux` or `zsh_mac` package, which is excluded from the common package by `configs/.stow-local-ignore`.

Deployment uses `--adopt` and may replace files in the checkout with existing regular files from the home directory. Links created before the move to `configs/` may need to be fixed manually.

### Setup

Run from the repository root

```bash
bash dotfiles-deploy.sh
```

Pass at most one flag per run:

| Flag | Description | Mandatory procedures | Optional package lists |
| --- | --- | --- | --- |
| `--minimal` | Select the minimal preset. | Native packages, Zsh as default shell, Homebrew, core CLI tools, dotfiles | Extended Homebrew |
| `--desktop` | Select the Linux desktop preset. | Native packages, yay on Arch, Zsh as default shell, Homebrew, core CLI tools, dotfiles | Native desktop packages, Nerd Fonts, extended Homebrew, Flatpak apps |
| `--wsl` | Select the WSL preset. | Native packages, yay on Arch, Zsh as default shell, Homebrew, core CLI tools, dotfiles | Extended Homebrew |
| `--mac` | Select the macOS preset. | Apple Command Line Tools, Finder preferences, Spaces order, Homebrew, core CLI tools, dotfiles | Nerd Fonts, extended Homebrew, Homebrew casks |
| `-s`, `--stow` | Apply dotfiles immediately with Stow, without the questionnaire. | — | — |
| `-a`, `--add-optionals` | Select optional packages for the current environment. | — | Depends on the environment |
| `-h`, `--help` | Show usage and available flags. | — | — |

`--minimal` works on supported Linux hosts, including WSL; `--desktop` requires Linux outside WSL, `--wsl` requires WSL, and `--mac` requires macOS. A mismatched preset exits with an error. Distribution checks remain in effect; yay is installed only on Arch.
