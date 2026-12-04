# Debian

## Initial setup

### Sudo access

If your user does not already have sudo access, run this command as root.

```bash
usermod -aG sudo USER_NAME
```

### WSL fast setup

Run these commands in an existing Debian WSL instance as a user with sudo access.

```bash
sudo apt update && sudo apt upgrade -y &&
sudo apt install git -y &&
git clone https://github.com/tylerwhite-dev/Dotfiles &&
chmod +x ~/Dotfiles/dotfiles-deploy.sh &&
bash ~/Dotfiles/dotfiles-deploy.sh --wsl
```

## System updates

### Update system packages

The routine update and cleanup examples use `nala`. The release upgrade uses APT. The update command also requires Homebrew and Flatpak; omit their commands if they are not installed.

```bash
sudo nala upgrade -y && brew upgrade -y && flatpak update -y
```

### Upgrade to a new Debian release

```bash
sudo apt update
sudo apt full-upgrade
```

Upgrade one release at a time. Check the [release notes](https://www.debian.org/releases/stable/release-notes/) for the target release. Update the Debian repository entries in `/etc/apt/sources.list` and any files under `/etc/apt/sources.list.d/` to use the target release's codename. Review third-party repositories separately and disable those that do not support the target release. Then run:

```bash
sudo apt update
sudo apt upgrade --without-new-pkgs
sudo apt full-upgrade
sudo reboot
```

## Packages

### APT

#### Base tools

```text
nala git git-lfs curl ssh zsh build-essential wl-clipboard wmctrl
```

#### Desktop applications and utilities

```text
flatpak firefox-esr alacritty timeshift gparted
```

#### Development

```text
qt6-base-dev qtcreator qt6-declarative-dev qml6-module-qtquick qml6-module-qtquick-controls
```

### Other package managers

See [Homebrew](brew.md) for installation and the formula list. See [Flatpak](flatpak.md) for remote management and maintenance.

## System setup

### SSH

```bash
sudo systemctl enable --now ssh
```

### Shared setup

- [Set Zsh as the default shell](system/shell.md)
- [Troubleshoot Timeshift scheduled snapshots](system/backups.md#timeshift-scheduled-snapshots)
- [Configure GNOME](gui/gnome.md)

## Maintenance

### Clean up system packages

```bash
sudo nala autoremove -y && sudo nala clean
```

See the [Homebrew](brew.md#maintenance) and [Flatpak](flatpak.md#maintenance) guides for cleanup commands.
