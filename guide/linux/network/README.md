# Networking

- [Static IPv4 with NetworkManager](#static-ipv4-with-networkmanager)
- [Direct Ethernet connection to a device](#direct-ethernet-connection-to-a-device)
- [Apply a profile over SSH with automatic rollback](#apply-a-profile-over-ssh-with-automatic-rollback)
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

## Direct Ethernet connection to a device

For a device at `192.168.88.10/24`, create a separate Ethernet profile with an unused address in the same subnet. Replace `enp3s0` with the interface shown by `nmcli device status`.

```bash
sudo nmcli connection add type ethernet ifname enp3s0 \
  con-name equipment-local connection.autoconnect no \
  ipv4.method manual ipv4.addresses 192.168.88.224/24 \
  ipv4.never-default yes

sudo nmcli connection up equipment-local ifname enp3s0
```

The profile leaves the IPv4 gateway and DNS servers unset. `ipv4.never-default yes` prevents it from becoming the default IPv4 connection. IPv6 routing is configured separately. See the [NetworkManager IPv4 settings](https://networkmanager.dev/docs/api/latest/settings-ipv4.html).

```bash
ip -4 route get 192.168.88.10
ping -c 3 192.168.88.10
```

The route should show `dev enp3s0` and `src 192.168.88.224`. If the device does not answer ICMP, check the service you normally use to reach it. To switch back, activate the previous profile on the same interface.

## Apply a profile over SSH with automatic rollback

Changing the address or gateway on the interface carrying SSH can disconnect your session. Prepare a separate profile before switching, and keep the working profile available. If the change is expected to disconnect SSH, run the switch from a local console or an independent management connection so you can confirm it after testing access through the new address.

Check that `checkpoint` appears in `nmcli device help`. Replace `DEVICE` with the interface and `NEW_PROFILE` with the name of the prepared profile.

```bash
sudo nmcli device checkpoint --timeout 120 "DEVICE" -- \
  nmcli connection up "NEW_PROFILE" ifname "DEVICE"
```

Use a second session to verify access before typing `Yes` in the terminal that ran the command. If you cannot verify access, decline the change or let the 120-second timer expire. NetworkManager then rolls back the interface to its previous state. See the [NetworkManager checkpoint example](https://networkmanager.dev/docs/api/latest/nmcli-examples.html).
