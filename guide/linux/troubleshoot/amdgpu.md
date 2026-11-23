# AMDGPU freezes on Arch

These notes record recovery and kernel parameter experiments on an Arch setup using `mkinitcpio`.

## Attempt recovery without rebooting

Check that `dri/1` refers to the affected GPU on your system.

```bash
sudo cat /sys/kernel/debug/dri/1/amdgpu_gpu_recover
```

## Kernel parameter experiments

### dcdebugmask

This attempt did not resolve the freeze after toggling power saver.

open config

```bash
sudo nano /etc/mkinitcpio.d/linux.preset
```

add flags or create `default_options`

```
default_options="amdgpu.runpm=0 amdgpu.dcdebugmask=0x10"
```

update

```bash
sudo mkinitcpio -P
```

reboot

### ppfeaturemask

The outcome of this attempt was not recorded.

open config

```bash
sudo nano /etc/kernel/cmdline
```

add this to the end of line

```
amdgpu.ppfeaturemask=0xfff73fff
```

rebuild .efi file

```bash
sudo mkinitcpio -P
```

reboot

## Verify the active kernel parameters

After rebooting, check that the intended parameter is present.

```bash
cat /proc/cmdline
```
