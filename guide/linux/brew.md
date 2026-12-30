# Homebrew on Linux

## Installation and setup

### Install Homebrew

See the [Homebrew website](https://brew.sh).

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Add Homebrew to PATH

For the Linux installation shown here, add the Homebrew binary directory to your shell's PATH.

```bash
export PATH="/home/linuxbrew/.linuxbrew/bin:$PATH"
```

### Verify the installation

```bash
which brew
```

## Packages

On Linux, the deploy script also installs `ca-certificates` with Homebrew after
setting up Homebrew.

### Formulae

The deploy script offers these formulae for selection. When zsh is selected,
it preselects `starship`, `zsh-autosuggestions`, `zsh-syntax-highlighting`,
`pfetch-rs`, `herdr`, `zoxide`, and `stow`; outside the minimal preset it also
preselects `fzf` and `eza`. The WSL, desktop, and macOS presets add more defaults.

#### Shell and terminal

```text
starship zoxide fzf eza zsh-autosuggestions zsh-syntax-highlighting pfetch-rs fastfetch taproom hf herdr tmux zellij
```

#### Utilities

```text
lazygit lazyjournal mailsy tio yazi superfile zip stow nvtop btop macmon hexyl dust duf fd ripgrep jq typtea typioca rtk-ai/tap/rtk
```

#### Development

```text
fresh-editor neovim lazydocker nvm rustup uv sdkman-cli go qt bun podman cmake ninja mise hyperfine lazysql
```

#### Media

```text
yt-dlp ffmpeg ffmpeg-full imagemagick imagemagick-full aria2 SurgeDM/tap/surge
```

#### AI tools

```text
opencode hermes-agent pi-coding-agent codex claude-code kimi-code antigravity-cli openclaw cline
```

### Fonts installed as casks

```text
font-jetbrains-mono-nerd-font font-hack-nerd-font font-zed-mono-nerd-font font-meslo-lg-nerd-font font-adwaita-mono-nerd-font font-commit-mono-nerd-font font-fira-code-nerd-font font-adwaita-sans font-inter font-roboto
```

## Additional repositories

### Homebrew taps

The deploy script adds and trusts `sdkman/tap` when `sdkman-cli` is selected,
adds `rtk-ai/tap` when `rtk-ai/tap/rtk` is selected, and adds and trusts
`SurgeDM/tap` when `SurgeDM/tap/surge` is selected.

## Maintenance

### Update formulae and casks

```bash
brew upgrade
```

### Remove unused dependencies and clean the cache

```bash
brew autoremove
brew cleanup --prune=all
```
