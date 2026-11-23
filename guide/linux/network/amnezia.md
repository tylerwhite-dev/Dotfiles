# Amnezia on Arch Linux

Download the client from [Amnezia VPN releases](https://github.com/amnezia-vpn/amnezia-client/releases).

## Connection troubleshooting

The following workaround changes DNS resolution through `systemd-resolved`. See the [reported connection issue](https://github.com/amnezia-vpn/amnezia-client/issues/792#issuecomment-2508097498) for the original context.

```bash
sudo systemctl enable systemd-resolved.service && sudo systemctl start systemd-resolved.service
```

```bash
sudo ln -sf ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
```

Restart NetworkManager.

```bash
sudo systemctl restart NetworkManager
```
