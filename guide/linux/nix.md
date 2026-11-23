# Nix

## Installation

### Multi-user (recommended)

```bash
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --daemon
```

### Single-user installation

```bash
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --no-daemon
```

### Verify the installation

Open a new shell and run `nix --version`.

## Channels

### List channels

```bash
nix-channel --list
```

### Add the unstable channel

```bash
nix-channel --add https://nixos.org/channels/nixpkgs-unstable nixpkgs-unstable
```

## Manage packages with nix-env

Search [Nix packages](https://search.nixos.org/packages) for package attributes.

### Show installed

```bash
nix-env -q
```

### Install by attribute

```bash
nix-env -iA nixpkgs.[pkg]
```

### Install from a Nix file

```bash
nix-env -f [pkgsfile].nix -i
```

### Remove

```bash
nix-env -e [pkg]
```
