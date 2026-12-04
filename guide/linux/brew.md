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

### Formulae

The deploy script offers these formulae for selection. When zsh is selected,
it preselects `starship`, `zsh-autosuggestions`, `zsh-syntax-highlighting`,
`pfetch-rs`, `zoxide`, `tmux`, and `stow`.

#### Shell and terminal

```text
starship zoxide fzf eza zsh-autosuggestions zsh-syntax-highlighting pfetch-rs fastfetch taproom herdr tmux zellij
```

#### Utilities

```text
lazygit lazyjournal lazydocker mailsy tio yazi superfile zip stow nvtop btop macmon dust duf fd ripgrep typtea typioca
```

#### Development

```text
fresh-editor neovim mise nvm rustup uv sdkman-cli go qt zig bun cmake ninja
```

#### Media

```text
yt-dlp ffmpeg ffmpeg-full imagemagick imagemagick-full
```

#### AI tools

```text
opencode hermes-agent pi-coding-agent codex claude-code antigravity-cli openclaw
```

### Fonts installed as casks

```text
font-jetbrains-mono-nerd-font font-hack-nerd-font font-zed-mono-nerd-font font-meslo-lg-nerd-font font-adwaita-mono-nerd-font font-commit-mono-nerd-font font-fira-code-nerd-font
```

## Additional repositories

### SDKMAN tap

The deploy script adds and trusts `sdkman/tap` when `sdkman-cli` is selected.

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
