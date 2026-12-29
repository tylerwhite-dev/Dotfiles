#!/usr/bin/env python3
"""Select an installation disk and save a layout preset to the archinstall profile."""

import argparse
import json
import os
from pathlib import Path
import shlex
import shutil
import stat
import subprocess
import sys
import tempfile
import uuid

MIB = 1024**2
GIB = 1024**3
SYS_BLOCK = Path("/sys/class/block")
SYS_DEV_BLOCK = Path("/sys/dev/block")
CMDLINE = Path("/proc/cmdline")


def check_environment():
    if sys.platform != "linux" or os.geteuid() != 0:
        raise ValueError("Run as root from the Arch ISO.")
    if not Path("/sys/firmware/efi").is_dir():
        raise ValueError("Boot the Arch ISO in UEFI mode.")
    for command in ("lsblk", "blockdev", "findmnt"):
        if shutil.which(command) is None:
            raise ValueError(f"{command} is required.")


def lsblk(*args):
    output = subprocess.check_output(["lsblk", "--json", *args])
    return json.loads(output)["blockdevices"]


def backing_disks(devices):
    disks = set()
    seen = set()
    while devices:
        device = devices.pop().resolve(strict=True)
        if device in seen:
            continue
        seen.add(device)

        if (device / "partition").exists():
            devices.append(device.parent)
            continue

        slaves = list((device / "slaves").glob("*"))
        if slaves:
            devices.extend(slaves)
        elif not (device / "loop").exists() and not (device / "dm").exists():
            disks.add(device.name)
    return disks


def boot_disks():
    sources = []
    for mountpoint in ("/run/archiso/bootmnt", "/run/archiso/img_dev"):
        result = subprocess.run(
            ["findmnt", "--noheadings", "--output", "MAJ:MIN", "--mountpoint", mountpoint],
            capture_output=True, text=True, check=False,
        )
        if result.returncode == 1 and not result.stderr.strip():
            continue  # The mount may have been released after copying the ISO to RAM.
        result.check_returncode()
        sources.extend(SYS_DEV_BLOCK / number for number in result.stdout.split())

    disks = backing_disks(sources)
    if disks:
        return disks

    # Ventoy normally appears at bootmnt as a device-mapper device. Its mapping
    # can also identify the USB disk when the ISO mount has been released.
    ventoy = [
        name.parent.parent for name in SYS_BLOCK.glob("dm-*/dm/name")
        if name.read_text().strip().casefold().startswith("ventoy")
    ]
    disks = backing_disks(ventoy)
    if disks:
        return disks

    params = dict(arg.split("=", 1) for arg in shlex.split(CMDLINE.read_text()) if "=" in arg)
    for device, label, uuid_key in (
        ("archisodevice", "archisolabel", "archisosearchuuid"),
        ("img_dev", "img_label", None),
    ):
        sources = []
        if device in params:
            sources.append(Path(params[device]))
        if label in params:
            sources.append(Path("/dev/disk/by-label", params[label]))
        if uuid_key and uuid_key in params:
            sources.append(Path("/dev/disk/by-uuid", params[uuid_key]))
        disks.update(backing_disks([
            SYS_BLOCK / source.resolve().name for source in sources if source.is_block_device()
        ]))
    if not disks:
        raise ValueError("Cannot identify the Arch ISO boot device. Reboot with copytoram=n and try again.")
    return disks


def select_disk():
    protected = boot_disks()
    devices = lsblk("--nodeps", "--output", "PATH,TYPE,RO,SIZE,MODEL")
    writable_disks = [
        device for device in devices
        if device["type"] == "disk" and device["ro"] == 0 and Path(device["path"]).name not in protected
    ]
    disks = {str(number): device for number, device in enumerate(writable_disks, 1)}
    if not disks:
        raise ValueError("No writable installation disks found after excluding the boot media.")

    print("Available writable disks:")
    for number, device in disks.items():
        model = device["model"] or ""
        print(f"{number}) {device['path']}  {device['size']}  {model}")

    selected = disks.get(input("Select installation disk: ").strip())
    if selected is None:
        raise ValueError("Invalid disk number.")
    return selected["path"]


def check_disk(disk):
    if not Path(disk).is_block_device():
        raise ValueError(f"Block device {disk} is unavailable.")
    if Path(disk).resolve().name in boot_disks():
        raise ValueError(f"{disk} is the Arch ISO boot device.")

    devices = lsblk("--tree", "--output", "TYPE,RO,MOUNTPOINTS", "--", disk)
    if len(devices) != 1 or devices[0]["type"] != "disk" or devices[0]["ro"] != 0:
        raise ValueError(f"{disk} must be a writable whole disk.")

    while devices:
        device = devices.pop()
        if device["ro"] != 0:
            raise ValueError(f"{disk} contains a read-only device.")
        if any(device["mountpoints"] or []):
            raise ValueError(f"{disk} has a mounted filesystem or active swap.")
        if device["type"] not in ("disk", "part"):
            raise ValueError(f"{disk} has an active block device mapping.")
        devices.extend(device.get("children", []))


def blockdev(option, disk):
    return int(subprocess.check_output(["blockdev", option, "--", disk]))


def select_data_percent():
    print("\nLayout presets (space after EFI):")
    print("1) Full disk  - 100% for Arch Linux")
    print("2) Split disk - 50% for Arch Linux, 50% reserved for exFAT")
    match input("Layout preset [1]: ").strip() or "1":
        case "1":
            return 0
        case "2":
            return 50
        case _:
            raise ValueError("Invalid layout preset.")


def select_filesystem():
    print("\nRoot filesystem:")
    print("1) Btrfs with subvolumes and ZSTD compression")
    print("2) ext4")
    match input("Root filesystem [1]: ").strip() or "1":
        case "1":
            return "btrfs"
        case "2":
            return "ext4"
        case _:
            raise ValueError("Invalid root filesystem.")


def configure_layout(config, disk, disk_bytes, sector_size, data_percent, filesystem):
    # Keep partition boundaries on MiB multiples and leave room for both GPT headers.
    disk_end = disk_bytes // MIB - 1
    efi_start = 1
    efi_size = 1024
    root_start = efi_start + efi_size
    usable_size = disk_end - root_start
    data_size = usable_size * data_percent // 100
    root_size = usable_size - data_size
    if root_size * MIB < 32 * GIB:
        raise ValueError("Not enough space: the root partition requires at least 32 GiB.")

    def size(mib):
        return {
            "value": mib,
            "unit": "MiB",
            "sector_size": {"value": sector_size, "unit": "B"},
        }

    root = {
        "obj_id": str(uuid.uuid4()),
        "status": "create",
        "type": "primary",
        "start": size(root_start),
        "size": size(root_size),
        "fs_type": filesystem,
        "mountpoint": "/",
        "flags": [],
        "mount_options": [],
        "btrfs": [],
        "dev_path": None,
    }
    if filesystem == "btrfs":
        root["mountpoint"] = None
        root["mount_options"] = ["compress=zstd"]
        root["btrfs"] = [
            {"name": "@", "mountpoint": "/"},
            {"name": "@home", "mountpoint": "/home"},
            {"name": "@log", "mountpoint": "/var/log"},
            {"name": "@pkg", "mountpoint": "/var/cache/pacman/pkg"},
            {"name": "@.snapshots", "mountpoint": "/.snapshots"},
        ]

    config["disk_config"] = {
        "config_type": "manual_partitioning",
        "device_modifications": [
            {
                "device": disk,
                "wipe": True,
                "partitions": [
                    {
                        "obj_id": str(uuid.uuid4()),
                        "status": "create",
                        "type": "primary",
                        "start": size(efi_start),
                        "size": size(efi_size),
                        "fs_type": "fat32",
                        "mountpoint": "/boot",
                        "flags": ["boot", "esp"],
                        "mount_options": [],
                        "btrfs": [],
                        "dev_path": None,
                    },
                    root,
                ],
            }
        ],
    }
    if data_percent:
        packages = list(config.get("packages", []))
        if "exfatprogs" not in packages:
            packages.append("exfatprogs")
        config["packages"] = packages

    print(f"\nPlanned layout for {disk}:")
    print(f"EFI:   {efi_size * MIB / GIB:g} GiB")
    print(f"Root:  {root_size * MIB / GIB:.2f} GiB ({filesystem})")
    if data_percent:
        print(f"exFAT: {data_size * MIB / GIB:.2f} GiB reserved for manual formatting after install")


def main():
    argparse.ArgumentParser(description=__doc__).parse_args()
    check_environment()

    profile = Path(__file__).with_name("user_configuration.json").resolve()
    with profile.open(encoding="utf-8") as file:
        config = json.load(file)

    while True:
        disk = select_disk()
        check_disk(disk)
        sequence = blockdev("--getdiskseq", disk)
        data_percent = select_data_percent()
        filesystem = select_filesystem()
        disk_bytes = blockdev("--getsize64", disk)
        sector_size = blockdev("--getss", disk)

        current = subprocess.check_output(
            ["lsblk", "--output", "NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINTS,MODEL", "--", disk],
            text=True,
        )
        print(f"\nCurrent partitions:\n{current.rstrip()}")
        candidate = config.copy()
        configure_layout(candidate, disk, disk_bytes, sector_size, data_percent, filesystem)
        print(f"Installation with this layout will erase all data on {disk}.")
        answer = input("Save layout? [y]es / [r]eselect disk / [N]o: ").strip().lower()
        if answer == "r":
            continue
        if answer not in ("y", "yes"):
            return 0
        break

    with tempfile.TemporaryDirectory(prefix=".archinstall-", dir=profile.parent) as temp_dir:
        temp_config = Path(temp_dir, profile.name)
        with temp_config.open("w", encoding="utf-8") as file:
            json.dump(candidate, file, indent=4)
            file.write("\n")
        temp_config.chmod(stat.S_IMODE(profile.stat().st_mode))

        check_disk(disk)
        if blockdev("--getdiskseq", disk) != sequence:
            raise ValueError(f"{disk} changed during selection.")
        temp_config.replace(profile)

    print(f"\nSaved layout to {profile}")
    print(f"WARNING: Starting installation with this configuration will erase all data on {disk}.")
    answer = input("Run archinstall with this configuration now? [y/N]: ").strip().lower()
    if answer not in ("y", "yes"):
        return 0

    check_disk(disk)
    if blockdev("--getdiskseq", disk) != sequence:
        raise ValueError(f"{disk} changed during selection.")
    result = subprocess.run(["archinstall", "--config", str(profile)], check=False)
    return result.returncode if result.returncode >= 0 else 128 - result.returncode


if __name__ == "__main__":
    try:
        sys.exit(main())
    except EOFError:
        sys.exit("Installation cancelled.")
    except KeyboardInterrupt:
        print("\nInstallation interrupted.", file=sys.stderr)
        sys.exit(130)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
