# Networking

- [Static IPv4 with NetworkManager](#static-ipv4-with-networkmanager)
- [Amnezia connection issues on Arch](amnezia.md)

## Static IPv4 with NetworkManager

### Check NetworkManager status

```bash
systemctl is-active NetworkManager
```

### Configure the connection

#### Show current connections

```bash
nmcli connection show
```

#### Set the address, gateway, and DNS

Replace `NAME`, the address, gateway, and DNS servers with those for your network.

```bash
sudo nmcli connection modify "NAME" \
  ipv4.method manual \
  ipv4.addresses "192.168.88.224/24" \
  ipv4.gateway "192.168.88.1" \
  ipv4.dns "8.8.8.8 1.1.1.1"
```

#### Apply the configuration

Changing the address or gateway can disconnect your SSH session. Replace `DEVICE` with the interface name.

```bash
sudo nmcli con reload && sudo nmcli device reapply "DEVICE"
```

#### Verify

```bash
nmcli connection show "NAME" | grep ipv4
```

#### Return to DHCP

```bash
sudo nmcli connection modify "NAME" \
  ipv4.method auto \
  ipv4.addresses "" \
  ipv4.gateway "" \
  ipv4.dns "" && sudo nmcli con up "NAME"
```
