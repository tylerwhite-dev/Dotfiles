# Ly

This setup builds Ly with systemd support. The dependency names and the `gdm3` example apply to a Debian-style setup.

## Dependencies

Install Zig and the build dependencies.

```text
build-essential libpam0g-dev libxcb-xkb-dev xauth xserver-xorg brightnessctl
```

## Build and install

```bash
zig build installexe -Dinit_system=systemd
```

## Switch display managers

Run these commands from a text console. Replace `gdm3` if your current display manager uses a different service.

```bash
sudo systemctl daemon-reload

sudo systemctl disable --now gdm3  # disable current DM
sudo systemctl disable getty@tty2.service

sudo systemctl enable --now ly@tty2.service
```
