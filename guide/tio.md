# tio

## Serial port access on Linux

Add your user to the group that owns the serial device. The typical groups are `uucp` and `dialout`. Use the command for your system.

```bash
sudo usermod -aG uucp $USER
```

Or, on systems that use `dialout`.

```bash
sudo usermod -aG dialout $USER
```

Sign out and back in to apply the group change.

## Usage

```bash
tio [options] /dev/tty[x]
```

## Example

```bash
tio /dev/ttyUSB0 -b 921600
```
