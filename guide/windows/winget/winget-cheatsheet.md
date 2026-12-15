# Winget Cheat Sheet

## Package Management
- **Search for a package**: `winget search <name>`
- **Install a package**: `winget install <name>`
- **Uninstall a package**: `winget uninstall <name>`
- **List installed packages**: `winget list`
- **Package info**: `winget info <name>`

## Maintenance
- **Update all packages**: `winget upgrade --all`
- **Check for updates**: `winget upgrade`

## Sync (Import/Export)
- **Export current settings**: `winget export --output <file>.json`
- **Import from a file**: `winget import --import-file <file>.json`

## Install scope

`--scope` takes only `user` or `machine`.

- **Install for the current user**: `winget install --id <id> --scope user`
- **Install for all users**: `winget install --id <id> --scope machine`
- **Check supported scopes**: `winget show --id <id>`
- **List only one scope**: `winget list --scope user`
- **Upgrade one scope**: `winget upgrade --id <id> --scope machine`
- **Uninstall one scope**: `winget uninstall --id <id> --scope machine`
