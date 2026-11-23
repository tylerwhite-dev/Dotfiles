# Zram

## Install the generator on Fedora

```bash
sudo dnf install zram-generator-defaults
```

## Configure zram

```bash
sudo nano /etc/systemd/zram-generator.conf
```

```ini
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
```

## Apply the configuration

```bash
sudo systemctl daemon-reload
sudo systemctl restart systemd-zram-setup@zram0.service
```

## Verify

```bash
zramctl
swapon --show
```
