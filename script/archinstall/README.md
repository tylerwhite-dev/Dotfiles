# Install Arch Linux with archinstall

Boot from the Arch Linux installation media in UEFI mode and connect to the internet. Then
run the following commands in the live environment.

Install Git:

```bash
pacman -Sy git
```

Clone the dotfiles repository:

```bash
git clone https://github.com/tylerwhite-dev/Dotfiles.git
```

Prepare the archinstall profile as root:

```bash
python3 ./Dotfiles/script/archinstall/install.py
```

Select the target disk and a layout preset. Both presets allocate a 1 GiB
FAT32 EFI partition mounted at `/boot` and split the remaining usable space
by percentage:

- **Full disk** allocates 100% to the Arch Linux root partition.
- **Split disk** allocates 50% to the Arch Linux root partition and reserves 50% at the end of the disk
  for exFAT. It adds `exfatprogs` to the profile's package list.

Choose **Btrfs** (the default) for subvolumes and ZSTD compression, or **ext4**
for a single filesystem mounted at `/`. Both presets require at least 32 GiB for
the root partition. The script displays the calculated sizes, saves the selected
disk and layout in `user_configuration.json`, and asks whether to open
`archinstall` with that file. Enter `y` to continue or press Enter to exit with
the profile saved. In archinstall, configure your user account and verify the
selected disk before starting the installation. **Installation erases all data
on the selected disk.**

## Create the exFAT partition

After a successful split-disk installation, use the shell on the live ISO. Run
`lsblk -o PATH,SIZE,MODEL,FSTYPE,MOUNTPOINTS` to identify the installed SSD, then
open it in `cfdisk` using its whole-disk path. Select the reserved free space,
choose **New**, set **Type** to **Microsoft basic data**, then choose **Write** and
**Quit**.

Run `partprobe` with the whole-disk path and check `lsblk -f` to identify the new
partition. Format only that new partition with `mkfs.exfat -L Data`, passing its
partition path. If `mkfs.exfat` is missing in the live environment, install
`exfatprogs` there first with `pacman -Sy exfatprogs`.
