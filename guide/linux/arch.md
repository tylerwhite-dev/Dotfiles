# Arch Linux

## Initial setup

### WSL fast setup

Install the official Arch Linux WSL image from PowerShell:

```powershell
wsl --install archlinux
```

On the first launch, Arch opens as `root`. Run these commands in Arch WSL:

```bash
pacman -Syu --noconfirm && pacman -S --needed git sudo --noconfirm &&
ARCH_USER=tyler &&
useradd -m -G wheel -s /bin/bash "$ARCH_USER" &&
passwd "$ARCH_USER" &&
printf '%s\n' '%wheel ALL=(ALL:ALL) ALL' > /etc/sudoers.d/10-wheel &&
chmod 0440 /etc/sudoers.d/10-wheel &&
visudo -cf /etc/sudoers
```

Set that user as the WSL default from PowerShell, then reopen Arch:

```powershell
wsl --manage archlinux --set-default-user tyler
```

Run the deployment as the new user:

```bash
git clone https://github.com/tylerwhite-dev/Dotfiles
chmod +x ~/Dotfiles/dotfiles-deploy.sh
bash ~/Dotfiles/dotfiles-deploy.sh --wsl
```

## System updates

### Update system packages

This command requires `yay`, Homebrew, and Flatpak. Omit the Homebrew or Flatpak command if it is not installed.

```bash
yay -Syyu && brew upgrade -y && flatpak update -y
```

## Packages

### Pacman

#### Desktop applications and utilities

```text
flatpak firefox alacritty ghostty gparted veracrypt virtualbox virtualbox-host-dkms linux-headers timeshift zed
```

#### GNOME

```text
gnome-console gnome-keyring gnome-browser-connector gnome-tweaks gcolor3
```

#### Development

```text
qtcreator docker
```

#### Filesystem tools

```text
dosfstools e2fsprogs btrfs-progs xfsprogs exfatprogs ntfs-3g
```

#### XCB libraries

```text
xcb-util-wm xcb-util-image xcb-util-keysyms xcb-util-renderutil xcb-util-cursor
```

### Other package managers

See [Homebrew](brew.md) for installation and the formula list. See [Flatpak](flatpak.md) for remote management and maintenance.

## System and application setup

### SSH

```bash
sudo systemctl enable --now sshd.service
```

### Printing

```bash
sudo pacman -S cups cups-pdf
```

```bash
sudo systemctl enable --now cups.service
```

```bash
sudo gpasswd -a $USER lp
```

### Applications and troubleshooting

- [Set up the Docker service and user access](../docker.md#enable-docker-and-set-user-access)
- [Amnezia installation and connection troubleshooting](network/amnezia.md)
- [AMDGPU freeze notes](troubleshoot/amdgpu.md)

### Shared setup

- [Set Zsh as the default shell](system/shell.md)
- [Troubleshoot Timeshift scheduled snapshots](system/backups.md#timeshift-scheduled-snapshots)
- [Configure GNOME](gui/gnome.md)

## Maintenance

### Clean up system packages

```bash
yay -Yc && yay -Scc
```

See the [Homebrew](brew.md#maintenance) and [Flatpak](flatpak.md#maintenance) guides for cleanup commands.
