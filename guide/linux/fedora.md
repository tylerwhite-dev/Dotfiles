# Fedora

## Initial setup

### WSL fast setup

```bash
sudo passwd $USER &&
sudo dnf config-manager setopt fedora-cisco-openh264.enabled=0 &&
sudo dnf upgrade -y &&
sudo dnf install git -y &&
git clone https://github.com/tylerwhite-dev/Dotfiles &&
chmod +x ~/Dotfiles/dotfiles-deploy.sh &&
bash ~/Dotfiles/dotfiles-deploy.sh --wsl
```

## Packages

### DNF

#### Base tools

```text
git git-lfs curl ssh zsh wl-clipboard wmctrl
```

#### Desktop applications and utilities

```text
flatpak firefox alacritty gparted timeshift
```

### Other package managers

See [Homebrew](brew.md) for installation and the formula list. See [Flatpak](flatpak.md) for remote management and maintenance.

## Repositories

### List and disable DNF repositories

List the enabled repositories.

```bash
sudo dnf repolist
```

To disable a repository, substitute its ID for `fedora-cisco-openh264`.

```bash
sudo dnf config-manager setopt fedora-cisco-openh264.enabled=0
```

### Remove the Fedora Flatpak remote

See [how to list Flatpak remotes](flatpak.md#remotes) before removing this one.

```bash
flatpak remote-delete fedora
```

### Terra

```bash
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release terra-gpg-keys
sudo dnf --refresh upgrade
sudo dnf install terra-release
```

## Application setup

### Docker

See [Docker installation on Fedora and service setup](../docker.md).

### Ghostty through COPR

```bash
sudo dnf copr enable scottames/ghostty
```

```bash
sudo dnf install ghostty
```

### VirtualBox through RPM Fusion

```bash
sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm
```

```bash
sudo dnf install virtualbox akmod-VirtualBox
```

For USB device access, add your user to `vboxusers`, then sign out and back in.

```bash
sudo usermod -aG vboxusers "$USER"
```

## System setup

### Memory and swap

See [zram setup](system/zram.md).

### Shared setup

- [Set Zsh as the default shell](system/shell.md)
- [Troubleshoot Timeshift scheduled snapshots](system/backups.md#timeshift-scheduled-snapshots)
- [Configure GNOME](gui/gnome.md)

## Maintenance

### Update system packages

```bash
sudo dnf upgrade -y
```

### Upgrade to a new Fedora release

Check that enabled third-party repositories support the target release. Update Fedora and reboot before downloading the new release.

```bash
sudo dnf --refresh upgrade
sudo reboot
```

After rebooting, replace `NN` with the target release and download the upgrade.

```bash
sudo dnf system-upgrade download --releasever=NN
```

After the download succeeds, start the upgrade.

```bash
sudo dnf system-upgrade reboot
```

### Clean up system packages

```bash
sudo dnf autoremove -y && sudo dnf clean all
```

If you use [Homebrew](brew.md#maintenance) or [Flatpak](flatpak.md#maintenance), update and clean them separately.
