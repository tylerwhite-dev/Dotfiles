# Storage

## Identify the device

```bash
lsblk -f
```

## Mount at boot with fstab

The fields in an `/etc/fstab` entry are:

`<device> <mount point> <fs type> <options> <dump> <fsck>`

```text
/dev/disk/by-uuid/0A80-FBA6 /mnt/0A80-FBA6 auto uid=1000,gid=1000,umask=0022,nosuid,nodev,nofail,x-gvfs-show 0 0
```

## Encrypted LUKS partition

The example uses `/dev/sda1`. Confirm the device with `lsblk -f` and substitute the intended partition before running the creation commands. Formatting erases its existing data.

### Create and format

```bash
sudo cryptsetup luksFormat /dev/sda1
sudo cryptsetup open /dev/sda1 backup
sudo mkfs.ext4 /dev/mapper/backup
```

### Open and mount

Run `sudo cryptsetup open /dev/sda1 backup` if the container is closed.

```bash
sudo mkdir -p /mnt/secure
sudo mount /dev/mapper/backup /mnt/secure
```

### Verify

```bash
df -h /mnt/secure
lsblk -f
```

### Unmount and close

```bash
sudo umount /mnt/secure
sudo cryptsetup close backup
```
