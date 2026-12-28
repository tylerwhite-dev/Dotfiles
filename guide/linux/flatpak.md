# Flatpak

## Remotes

List configured remotes.

```bash
flatpak remotes
```

```sh
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

See [Fedora](fedora.md#remove-the-fedora-flatpak-remote) for removing its preconfigured remote.

## Maintenance

### Update installed apps and runtimes

```bash
flatpak update
```

### Remove unused runtimes

```bash
flatpak uninstall --unused
```
