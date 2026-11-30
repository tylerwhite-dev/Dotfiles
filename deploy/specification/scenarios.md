# Deploy scenario map

This map points to the deployment contracts and current declarations. OpenSpec
defines required behavior; feature files define the current package catalog.

## Platforms and modes

| Host | Available named presets | Optional packages |
| --- | --- | --- |
| Arch, Debian/Ubuntu, Fedora outside WSL | `--server`, `--desktop` | Native desktop, Homebrew fonts and formulae, Flatpak apps |
| Supported Linux in WSL | `--wsl` | Native desktop, Homebrew fonts and formulae, Flatpak apps |
| macOS | `--mac` | Homebrew fonts, formulae and casks |

Without a flag, setup asks for procedures individually. `--add-optionals` (`-a`)
selects optional packages independently. `--stow` immediately applies dotfiles
without a questionnaire or a Stow availability check. See [CLI and compatibility](../../openspec/specs/deploy-cli/spec.md),
[procedure and package selection](../../openspec/specs/deploy-selection/spec.md),
and [preset membership](../config/scenarios.sh). Availability and execution
order are defined by [procedure order](../config/procedure-order.sh) and the
feature declarations.

## Workflow

The following workflow applies to interactive modes. `--stow` bypasses it and
runs the dotfiles action directly.

1. Startup checks the shell, terminal, catalog, host and mode: [CLI specification](../../openspec/specs/deploy-cli/spec.md).
2. The questionnaire offers procedures and packages, accounting for installed
   packages and defaults: [selection specification](../../openspec/specs/deploy-selection/spec.md).
3. Review, dependency approval, restart and cancellation are described in the
   [confirmation specification](../../openspec/specs/deploy-confirmation/spec.md).
4. Approved actions run in queue order: [execution specification](../../openspec/specs/deploy-execution/spec.md).
   Failure stops later actions without rolling back completed work.

On Arch, native package installation includes a full system upgrade. The dotfiles
procedure uses Stow `--adopt`, which can replace checkout files; preserve local
changes before running it. See the [setup and recovery guidance](../../README.md)
and the execution specification for details. Flatpak installation confirms its
own installation prompts automatically; system authentication may still be
required. Its current command is in [flatpak-apps.sh](../config/features/flatpak-apps.sh).

## Current declarations

- [Feature files](../config/features/) define procedures, platform availability,
  package groups, categories, aliases and actions. For example, see
  [native desktop packages](../config/features/native-desktop.sh),
  [extended Homebrew packages](../config/features/homebrew-extended.sh),
  [Flatpak apps](../config/features/flatpak-apps.sh),
  [fonts](../config/features/homebrew-fonts.sh) and
  [macOS casks](../config/features/homebrew-casks.sh).
- [Native requirements](../config/requirements.sh),
  [package requirements](../config/package-requirements.sh) and
  [post-install commands](../config/package-post-install.sh) define dependencies
  and package-specific actions.
- [Native packages](../config/features/native-packages.sh) and
  [package execution](../logic/executor.sh) show platform-specific packages and
  package-manager commands. [Setup settings](../config/settings.sh) contain
  shared execution settings.
