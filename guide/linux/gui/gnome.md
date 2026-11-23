# GNOME

## Window behavior

center new windows on the screen

```bash
gsettings set org.gnome.mutter center-new-windows true
```

smart focus behavior for new windows

```bash
gsettings set org.gnome.desktop.wm.preferences focus-new-windows 'smart'
```

## Extensions

- Blur my Shell
- Rounded Window Corners Reborn
- Dash to Panel

### Restore the Dash to Panel preset

Install and enable [Dash to Panel](https://github.com/home-sweet-gnome/dash-to-panel). Open its preferences and import [gnome-dock-config](gnome-dock-config) using the extension's import settings option. The preset includes monitor-specific settings, so review the panel layout after import.

## Application themes

### Qt

TODO

### Legacy GTK

install:
```
adw-gtk-theme
```

light theme:

```bash
gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3' && gsettings set org.gnome.desktop.interface color-scheme 'default'
```

dark theme:

```bash
gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' && gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
```

revert to default:

```bash
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita' && gsettings set org.gnome.desktop.interface color-scheme 'default'
```
