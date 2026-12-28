#!/usr/bin/env bash

package_group flatpak internet \
  org.telegram.desktop org.qbittorrent.qBittorrent com.mattermost.Desktop \
  org.mozilla.firefox com.discordapp.Discord com.google.Chrome org.gnome.Weather net.agalwood.Motrix
package_group flatpak work_media \
  md.obsidian.Obsidian com.bitwarden.desktop org.videolan.VLC \
  io.bassi.Amberol org.gnome.Snapshot com.github.johnfactotum.Foliate \
  app.drey.EarTag org.inkscape.Inkscape org.gnome.Decibels org.gnome.Loupe \
  org.libreoffice.LibreOffice com.obsproject.Studio com.spotify.Client \
  org.blender.Blender org.gnome.TextEditor
package_group flatpak development \
  dev.zed.Zed com.visualstudio.code ai.lmstudio.lm-studio com.jgraph.drawio.desktop me.iepure.devtoolbox
package_group flatpak system \
  com.belmoussaoui.Authenticator it.mijorus.gearlever org.localsend.localsend_app \
  com.mattjakeman.ExtensionManager com.github.tchx84.Flatseal \
  me.kozec.syncthingtk org.gnome.baobab

package_alias flatpak org.telegram.desktop "Telegram"
package_alias flatpak org.qbittorrent.qBittorrent "qBittorrent"
package_alias flatpak com.mattermost.Desktop "Mattermost"
package_alias flatpak org.mozilla.firefox "Firefox"
package_alias flatpak com.discordapp.Discord "Discord"
package_alias flatpak com.google.Chrome "Chrome"
package_alias flatpak org.gnome.Weather "Weather"
package_alias flatpak net.agalwood.Motrix "Motrix"
package_alias flatpak md.obsidian.Obsidian "Obsidian"
package_alias flatpak com.bitwarden.desktop "Bitwarden"
package_alias flatpak org.videolan.VLC "VLC"
package_alias flatpak io.bassi.Amberol "Amberol"
package_alias flatpak org.gnome.Snapshot "Snapshot"
package_alias flatpak com.github.johnfactotum.Foliate "Foliate"
package_alias flatpak app.drey.EarTag "Ear Tag"
package_alias flatpak org.inkscape.Inkscape "Inkscape"
package_alias flatpak org.gnome.Decibels "Decibels"
package_alias flatpak org.gnome.Loupe "Loupe"
package_alias flatpak org.libreoffice.LibreOffice "LibreOffice"
package_alias flatpak com.obsproject.Studio "OBS Studio"
package_alias flatpak com.spotify.Client "Spotify"
package_alias flatpak org.blender.Blender "Blender"
package_alias flatpak org.gnome.TextEditor "Text Editor"
package_alias flatpak dev.zed.Zed "Zed"
package_alias flatpak com.visualstudio.code "VS Code"
package_alias flatpak ai.lmstudio.lm-studio "LM Studio"
package_alias flatpak com.jgraph.drawio.desktop "draw.io"
package_alias flatpak me.iepure.devtoolbox "Dev Toolbox"
package_alias flatpak com.belmoussaoui.Authenticator "Authenticator"
package_alias flatpak it.mijorus.gearlever "Gear Lever"
package_alias flatpak org.localsend.localsend_app "LocalSend"
package_alias flatpak com.mattjakeman.ExtensionManager "Extension Manager"
package_alias flatpak com.github.tchx84.Flatseal "Flatseal"
package_alias flatpak me.kozec.syncthingtk "Syncthing GTK"
package_alias flatpak org.gnome.baobab "Disk Usage Analyzer"

package_category flatpak internet_apps "Internet" internet
package_category flatpak work_apps "Work & Media" work_media
package_category flatpak developer_apps "Dev tools" development
package_category flatpak system_apps "System" system

message_define error.flathub_configuration \
  "The selected flathub remote has an unexpected URL or a filter. Review its configuration before running setup again."

message_define status.flatpak_installed \
  "Flatpak is installed. Log out and back in after setup if applications do not appear in the desktop menu."

# WSL sessions may lack authorization for the system helper.
_flatpak_installation_scope() {
  if environment_is_wsl; then
    printf '%s' --user
  else
    printf '%s' --system
  fi
}

# Finds installed application IDs among the available choices.
flatpak_installed_packages() {
  local -n __flatpak_installed_result="$1"
  shift
  local __flatpak_installed_output __flatpak_installed_id __flatpak_candidate
  local -A __flatpak_installed_set=()
  __flatpak_installed_result=()
  command -v flatpak >/dev/null 2>&1 || return 0
  local scope
  scope="$(_flatpak_installation_scope)" || return
  __flatpak_installed_output="$(LC_ALL=C flatpak list "$scope" --app --columns=application)" || return
  while IFS= read -r __flatpak_installed_id; do
    [[ -n "$__flatpak_installed_id" ]] || continue
    __flatpak_installed_set["$__flatpak_installed_id"]=1
  done <<< "$__flatpak_installed_output"
  for __flatpak_candidate in "$@"; do
    if [[ -v "__flatpak_installed_set[$__flatpak_candidate]" ]]; then
      __flatpak_installed_result+=("$__flatpak_candidate")
    fi
  done
}

# Installs the CLI through the common native installer when absent.
action_install_flatpak_binary() {
  local platform="$1"
  command -v flatpak >/dev/null 2>&1 && return 0
  executor_install_native_items "$platform" package flatpak || return
  executor_require flatpak || return
  status_report status.flatpak_installed
}

# Summarizes remote rows and rejects an unexpected Flathub URL or filter.
_flatpak_remote_state() {
  local flathub_result_name="$1"
  local disabled_result_name="$2"
  local fedora_result_name="$3"
  local remotes="$4"
  local line name url filter options fields

  local -n __flatpak_flathub_result="$flathub_result_name"
  local -n __flatpak_disabled_result="$disabled_result_name"
  local -n __flatpak_fedora_result="$fedora_result_name"
  __flatpak_flathub_result=0
  __flatpak_disabled_result=0
  __flatpak_fedora_result=0
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    name="${line%%$'\t'*}"
    if [[ "$name" == fedora ]]; then __flatpak_fedora_result=1; fi
    [[ "$name" == flathub ]] || continue
    __flatpak_flathub_result=1
    fields="${line#*$'\t'}"
    url="${fields%%$'\t'*}"
    fields="${fields#*$'\t'}"
    filter="${fields%%$'\t'*}"
    options="${fields#*$'\t'}"
    case "${url%/}" in
      https://dl.flathub.org/repo) ;;
      *) return 1 ;;
    esac
    if [[ -n "$filter" && "$filter" != - ]]; then
      return 1
    fi
    if [[ ",${options//;/,}," == *,disabled,* ]]; then
      __flatpak_disabled_result=1
    fi
  done <<< "$remotes"
}

# Reports whether preparation and installation need no root privileges.
_flatpak_no_root_required() {
  local platform="${1:-}"
  local remotes scope
  local flathub_found=0 flathub_disabled=0 fedora_found=0
  local -a selected=()

  workflow_selected_packages selected flatpak_apps || return 1
  ((${#selected[@]} > 0)) || return 0
  command -v flatpak >/dev/null 2>&1 || return 1
  scope="$(_flatpak_installation_scope)" || return 1
  remotes="$(LC_ALL=C flatpak remotes "$scope" --show-disabled \
    --columns=name,url,filter,options)" || return 0
  _flatpak_remote_state flathub_found flathub_disabled fedora_found \
    "$remotes" || return 0
  if [[ "$scope" != --system ]]; then
    return 0
  fi
  if ((flathub_found == 0 || flathub_disabled)); then
    return 1
  fi
  if [[ "$platform" == fedora ]] && ((fedora_found)); then
    return 1
  fi
  return 0
}

# Validates existing configuration before modifying remotes. Tab-separated
# fields are parsed without IFS splitting, which would discard an empty filter.
action_prepare_flatpak() {
  local platform="$1" remotes scope
  local flathub_found=0 flathub_disabled=0 fedora_found=0
  local -a remote_executor=(executor_run_as_root)
  local -a selected=()
  workflow_selected_packages selected flatpak_apps || return
  ((${#selected[@]} > 0)) || return 0
  action_install_flatpak_binary "$platform" || return
  scope="$(_flatpak_installation_scope)" || return
  [[ "$scope" != --user ]] || remote_executor=(executor_run)
  remotes="$(LC_ALL=C flatpak remotes "$scope" --show-disabled \
    --columns=name,url,filter,options)" || return
  if ! _flatpak_remote_state flathub_found flathub_disabled fedora_found "$remotes"; then
    error_report error.flathub_configuration
    return 1
  fi
  if ((flathub_disabled)); then
    "${remote_executor[@]}" flatpak remote-modify "$scope" --enable flathub || return
  fi
  if ((flathub_found == 0)); then
    "${remote_executor[@]}" flatpak remote-add "$scope" --if-not-exists \
      flathub https://dl.flathub.org/repo/flathub.flatpakrepo || return
  fi
  if [[ "$scope" == --system && "$platform" == fedora ]] && ((fedora_found)); then
    executor_run_as_root flatpak remote-delete --system --force fedora || return
  fi
}

# Keeps installation confirmations on the terminal.
action_install_flatpak_apps() {
  local package scope
  local -a selected=()
  workflow_selected_packages selected flatpak_apps || return
  ((${#selected[@]} > 0)) || return 0
  scope="$(_flatpak_installation_scope)" || return
  for package in "${selected[@]}"; do
    executor_run flatpak install -y "$scope" flathub "$package" || return
  done
}

procedure_define flatpak_apps
procedure_handler flatpak_apps action_prepare_flatpak
procedure_finish_handler flatpak_apps action_install_flatpak_apps
procedure_platforms flatpak_apps arch debian fedora
procedure_requires_root flatpak_apps arch debian fedora
procedure_ready_probe flatpak_apps _flatpak_no_root_required
procedure_selectable flatpak_apps
procedure_installed_probe flatpak_apps flatpak_installed_packages
procedure_packages flatpak_apps \
  flatpak internet_apps \
  flatpak work_apps \
  flatpak developer_apps \
  flatpak system_apps
message_define procedure.flatpak_apps.question \
  "Select Linux applications to install with Flatpak?"
message_define procedure.flatpak_apps.label "Install selected Flatpak applications"
message_define procedure.flatpak_apps.description \
  "Install Flatpak if missing, configure Flathub, and install selected applications. Linux uses system installation; WSL uses per-user installation. On Fedora, remove the system fedora remote while retaining installed applications."
