#!/usr/bin/env bash

declare -ag _CATALOG_PROCEDURE_IDS=()
declare -ag _CATALOG_PROCEDURE_ORDER=()
declare -Ag _CATALOG_PROCEDURE_HANDLER=()
declare -Ag _CATALOG_PROCEDURE_FINISH_HANDLER=()
declare -Ag _CATALOG_PROCEDURE_PLATFORMS=()
declare -Ag _CATALOG_PROCEDURE_REQUIREMENT=()
declare -Ag _CATALOG_PROCEDURE_REQUIRES_ROOT=()
declare -Ag _CATALOG_PROCEDURE_SELECTABLE=()
declare -Ag _CATALOG_PROCEDURE_INSTALLED_PROBE=()
declare -Ag _CATALOG_PROCEDURE_DEFAULTS_HANDLER=()
declare -Ag _CATALOG_PROCEDURE_PACKAGE_REFS=()
declare -Ag _CATALOG_PROCEDURE_PLATFORM_PACKAGE_REFS=()
declare -Ag _CATALOG_PACKAGE_GROUPS=()
declare -Ag _CATALOG_PACKAGE_CATEGORY_LABELS=()
declare -Ag _CATALOG_PACKAGE_CATEGORY_REFS=()
declare -Ag _CATALOG_PACKAGE_ALIASES=()
declare -Ag _CATALOG_NATIVE_REQUIREMENTS=()
declare -Ag _CATALOG_PACKAGE_NEEDS=()
declare -Ag _CATALOG_PACKAGE_POST_INSTALL=()
declare -Ag _CATALOG_PACKAGE_POST_INSTALL_ARGS=()
declare -g _CATALOG_PACKAGE_POST_INSTALL_INVALID=no
declare -Ag _CATALOG_PROCEDURE_NEEDS=()
declare -Ag _CATALOG_PROCEDURE_READY_PROBE=()

# Names are resolved by platform; an absent platform needs no native package.
requirement_define() {
  _CATALOG_NATIVE_REQUIREMENTS["$1:$2"]="$3:$4"
}

package_requires() {
  local key="$1:$2"
  shift 2
  _CATALOG_PACKAGE_NEEDS["$key"]="$*"
}

# Registers one command and its arguments to run after a package is installed.
package_post_install() {
  if (($# < 3)) || [[ ! "$1" =~ ^[a-z][a-z0-9_]*$ || ! "$2" =~ ^[a-zA-Z0-9][a-zA-Z0-9._+@/-]*$ || ! "$3" =~ ^[a-zA-Z0-9][a-zA-Z0-9._+-]*$ ]]; then
    printf 'Invalid package post-install declaration.\n' >&2
    _CATALOG_PACKAGE_POST_INSTALL_INVALID=yes
    return 1
  fi
  local key="$1:$2"
  if [[ -v "_CATALOG_PACKAGE_POST_INSTALL[$key]" ]]; then
    printf 'Duplicate package post-install action: %s\n' "$key" >&2
    _CATALOG_PACKAGE_POST_INSTALL_INVALID=yes
    return 1
  fi
  shift 2
  local index=0 argument
  for argument in "$@"; do
    _CATALOG_PACKAGE_POST_INSTALL_ARGS["$key:$index"]="$argument"
    ((index += 1))
  done
  _CATALOG_PACKAGE_POST_INSTALL["$key"]="$index"
}

# Returns an argument array, or an empty array when no action is declared.
catalog_package_post_install() {
  local -n __catalog_post_result="$1"
  local __catalog_post_key="$2:$3" __catalog_post_index
  __catalog_post_result=()
  for ((__catalog_post_index = 0; __catalog_post_index < ${_CATALOG_PACKAGE_POST_INSTALL[$__catalog_post_key]:-0}; __catalog_post_index++)); do
    __catalog_post_result+=("${_CATALOG_PACKAGE_POST_INSTALL_ARGS[$__catalog_post_key:$__catalog_post_index]}")
  done
}

procedure_needs() {
  local id="$1"
  shift
  _CATALOG_PROCEDURE_NEEDS["$id"]="$*"
}

# Assigns a read-only check returning success when installation is unnecessary.
procedure_ready_probe() {
  _catalog_require_procedure "$1" || return
  _CATALOG_PROCEDURE_READY_PROBE["$1"]="$2"
}

catalog_ready_probe() {
  printf -v "$1" '%s' "${_CATALOG_PROCEDURE_READY_PROBE[$2]:-}"
}

catalog_native_requirement() {
  printf -v "$1" '%s' "${_CATALOG_NATIVE_REQUIREMENTS[$2:$3]:-}"
}

# Returns named native needs declared for a procedure, in declaration order.
catalog_procedure_needs() {
  local -n __catalog_proc_needs_result="$1"
  __catalog_proc_needs_result=()
  if [[ -n "${_CATALOG_PROCEDURE_NEEDS[$2]:-}" ]]; then
    read -r -a __catalog_proc_needs_result <<< "${_CATALOG_PROCEDURE_NEEDS[$2]}"
  fi
}

# Returns declared needs from matching sources; workflow removes duplicates.
# Sources without package requirements do not need package-group expansion.
catalog_package_needs() {
  local -n __catalog_pkg_needs_result="$1"
  local __catalog_pkg_needs_id="$2" __catalog_pkg_needs_platform="$3" __catalog_pkg_needs_package="$4"
  local __catalog_pkg_needs_reference __catalog_pkg_needs_source __catalog_pkg_needs_checked=' '
  local -a __catalog_pkg_needs_packages=() __catalog_pkg_needs_names=() __catalog_pkg_needs_found=() __catalog_pkg_needs_refs=()
  __catalog_pkg_needs_result=()
  _catalog_package_references __catalog_pkg_needs_refs "$__catalog_pkg_needs_id" "$__catalog_pkg_needs_platform"
  for __catalog_pkg_needs_reference in "${__catalog_pkg_needs_refs[@]}"; do
    __catalog_pkg_needs_source="${__catalog_pkg_needs_reference%%:*}"
    [[ "$__catalog_pkg_needs_checked" != *" $__catalog_pkg_needs_source "* ]] || continue
    __catalog_pkg_needs_checked+="$__catalog_pkg_needs_source "
    [[ -n "${_CATALOG_PACKAGE_NEEDS[$__catalog_pkg_needs_source:$__catalog_pkg_needs_package]:-}" ]] || continue
    catalog_packages __catalog_pkg_needs_packages "$__catalog_pkg_needs_id" \
      "$__catalog_pkg_needs_platform" "$__catalog_pkg_needs_source" || return
    [[ " ${__catalog_pkg_needs_packages[*]} " == *" $__catalog_pkg_needs_package "* ]] || continue
    read -r -a __catalog_pkg_needs_names \
      <<< "${_CATALOG_PACKAGE_NEEDS[$__catalog_pkg_needs_source:$__catalog_pkg_needs_package]}"
    __catalog_pkg_needs_found+=("${__catalog_pkg_needs_names[@]}")
  done
  __catalog_pkg_needs_result=("${__catalog_pkg_needs_found[@]}")
}

# Registers an optional display name; package identity remains source and ID.
package_alias() {
  (($# == 3)) || return 2
  local source="$1" package="$2" label="$3" key="$1:$2"
  if [[ ! "$source" =~ ^[a-z][a-z0-9_]*$ || -z "$package" || "$package" == *[[:space:]]* ||
    -z "${label//[[:space:]]/}" || "$label" == *[$'\n\r\t']* ]]; then
    printf 'Invalid package alias: %s\n' "$key" >&2
    return 1
  fi
  if [[ -v "_CATALOG_PACKAGE_ALIASES[$key]" ]]; then
    printf 'Package alias declared more than once: %s\n' "$key" >&2
    return 1
  fi
  _CATALOG_PACKAGE_ALIASES["$key"]="$label"
}

# Registers a package list under a unique source and group name.
package_group() {
  local source="$1"
  local group="$2"
  shift 2

  local key="${source}:${group}"

  if [[ -v "_CATALOG_PACKAGE_GROUPS[$key]" ]]; then
    printf 'Package group declared more than once: %s\n' "$key" >&2
    return 1
  fi
  if [[ -v "_CATALOG_PACKAGE_CATEGORY_LABELS[$key]" ]]; then
    printf 'Package group name is already used by a category: %s\n' "$key" >&2
    return 1
  fi

  _CATALOG_PACKAGE_GROUPS["$key"]="$*"
}

# Registers a labeled, ordered set of package groups for checkbox selection.
package_category() {
  local source="$1"
  local category="$2"
  local label="$3"
  shift 3

  local key="${source}:${category}"
  local member
  local member_key

  if [[ -v "_CATALOG_PACKAGE_CATEGORY_LABELS[$key]" ]]; then
    printf 'Package category declared more than once: %s\n' "$key" >&2
    return 1
  fi
  if [[ -v "_CATALOG_PACKAGE_GROUPS[$key]" ]]; then
    printf 'Package category name is already used by a group: %s\n' "$key" >&2
    return 1
  fi
  if [[ -z "$label" ]]; then
    printf 'Package category %s needs a label.\n' "$key" >&2
    return 1
  fi
  if (($# == 0)); then
    printf 'Package category %s needs at least one package group.\n' "$key" >&2
    return 1
  fi

  for member in "$@"; do
    member_key="${source}:${member}"
    if [[ ! -v "_CATALOG_PACKAGE_GROUPS[$member_key]" ]]; then
      printf 'Package category %s references an unknown package group: %s\n' \
        "$key" "$member_key" >&2
      return 1
    fi
    if [[ -z "${_CATALOG_PACKAGE_GROUPS[$member_key]}" ]]; then
      printf 'Package category %s references an empty package group: %s\n' \
        "$key" "$member_key" >&2
      return 1
    fi
  done

  _CATALOG_PACKAGE_CATEGORY_LABELS["$key"]="$label"
  _CATALOG_PACKAGE_CATEGORY_REFS["$key"]="$*"
}

# Starts a procedure record with empty optional fields.
procedure_define() {
  local id="$1"

  if [[ -v "_CATALOG_PROCEDURE_HANDLER[$id]" ]]; then
    printf 'Procedure declared more than once: %s\n' "$id" >&2
    return 1
  fi

  _CATALOG_PROCEDURE_IDS+=("$id")
  _CATALOG_PROCEDURE_HANDLER["$id"]=""
  _CATALOG_PROCEDURE_FINISH_HANDLER["$id"]=""
  _CATALOG_PROCEDURE_PLATFORMS["$id"]=""
  _CATALOG_PROCEDURE_REQUIREMENT["$id"]=""
  _CATALOG_PROCEDURE_REQUIRES_ROOT["$id"]=""
  _CATALOG_PROCEDURE_SELECTABLE["$id"]="no"
  _CATALOG_PROCEDURE_INSTALLED_PROBE["$id"]=""
  _CATALOG_PROCEDURE_DEFAULTS_HANDLER["$id"]=""
  _CATALOG_PROCEDURE_PACKAGE_REFS["$id"]=""
}

# Fails when a declaration refers to an unknown procedure ID.
_catalog_require_procedure() {
  local id="$1"

  if [[ ! -v "_CATALOG_PROCEDURE_HANDLER[$id]" ]]; then
    printf 'Unknown procedure: %s\n' "$id" >&2
    return 1
  fi
}

# Assigns the action function used to execute a procedure.
procedure_handler() {
  _catalog_require_procedure "$1" || return
  _CATALOG_PROCEDURE_HANDLER["$1"]="$2"
}

# Assigns an optional handler to run with direct terminal output after the action.
procedure_finish_handler() {
  _catalog_require_procedure "$1" || return
  _CATALOG_PROCEDURE_FINISH_HANDLER["$1"]="$2"
}

# Assigns the platform families on which a procedure is available.
procedure_platforms() {
  local id="$1"
  shift

  _catalog_require_procedure "$id" || return
  _CATALOG_PROCEDURE_PLATFORMS["$id"]="$*"
}

# Assigns an optional procedure dependency.
procedure_requires() {
  _catalog_require_procedure "$1" || return
  _CATALOG_PROCEDURE_REQUIREMENT["$1"]="$2"
}

# Marks a procedure as requiring root privileges on the listed platforms.
procedure_requires_root() {
  local id="$1"
  shift

  _catalog_require_procedure "$id" || return

  if (($# == 0)); then
    printf 'Root requirement for procedure %s needs at least one platform.\n' "$id" >&2
    return 1
  fi

  _CATALOG_PROCEDURE_REQUIRES_ROOT["$id"]="$*"
}

# Marks a procedure as offering a package-by-package checkbox selection.
procedure_selectable() {
  _catalog_require_procedure "$1" || return
  _CATALOG_PROCEDURE_SELECTABLE["$1"]="yes"
}

# Assigns the function that reports which of a procedure's packages exist already.
procedure_installed_probe() {
  _catalog_require_procedure "$1" || return
  _CATALOG_PROCEDURE_INSTALLED_PROBE["$1"]="$2"
}

# Assigns a read-only handler (result_array_name, platform, mode) for defaults.
procedure_defaults_handler() {
  _catalog_require_procedure "$1" || return
  _CATALOG_PROCEDURE_DEFAULTS_HANDLER["$1"]="$2"
}

# Attaches one or more source and package-group references to a procedure.
procedure_packages() {
  local id="$1"
  shift

  local package_source
  local package_group_name
  local reference

  _catalog_require_procedure "$id" || return

  if (($# == 0 || $# % 2 != 0)); then
    printf 'Package groups for procedure %s must be provided in pairs.\n' "$id" >&2
    return 1
  fi

  while (($# > 0)); do
    package_source="$1"
    package_group_name="$2"
    shift 2
    reference="${package_source}:${package_group_name}"
    _CATALOG_PROCEDURE_PACKAGE_REFS["$id"]+="${_CATALOG_PROCEDURE_PACKAGE_REFS[$id]:+ }${reference}"
  done
}

# Adds package references that apply only to one supported platform.
procedure_packages_for_platform() {
  local id="$1" platform="$2" source group key
  shift 2
  _catalog_require_procedure "$id" || return
  if (($# == 0 || $# % 2 != 0)) || [[ " ${_CATALOG_PROCEDURE_PLATFORMS[$id]} " != *" $platform "* ]]; then
    printf 'Invalid platform package groups for procedure %s: %s\n' "$id" "$platform" >&2
    return 1
  fi
  key="$id:$platform"
  while (($#)); do
    source="$1"; group="$2"; shift 2
    _CATALOG_PROCEDURE_PLATFORM_PACKAGE_REFS["$key"]+="${_CATALOG_PROCEDURE_PLATFORM_PACKAGE_REFS[$key]:+ }${source}:${group}"
  done
}

_catalog_package_references() {
  local -n __catalog_refs_result="$1"
  local __catalog_refs_id="$2" __catalog_refs_platform="$3"
  __catalog_refs_result=()
  read -r -a __catalog_refs_result <<< "${_CATALOG_PROCEDURE_PACKAGE_REFS[$__catalog_refs_id]} ${_CATALOG_PROCEDURE_PLATFORM_PACKAGE_REFS[$__catalog_refs_id:$__catalog_refs_platform]:-}"
}

# Sets the execution queue independently of feature declaration order.
procedure_order() {
  _CATALOG_PROCEDURE_ORDER=("$@")
}

# Copies queued IDs, omitting procedures whose requirements are not enabled.
catalog_procedure_ids() {
  local -n __catalog_ids_result="$1"
  local __catalog_ids_id __catalog_ids_requirement
  local -A __catalog_ids_enabled=()

  __catalog_ids_result=()
  for __catalog_ids_id in "${_CATALOG_PROCEDURE_ORDER[@]}"; do
    __catalog_ids_requirement="${_CATALOG_PROCEDURE_REQUIREMENT[$__catalog_ids_id]:-}"
    if [[ -n "$__catalog_ids_requirement" && ! -v "__catalog_ids_enabled[$__catalog_ids_requirement]" ]]; then
      continue
    fi
    __catalog_ids_result+=("$__catalog_ids_id")
    __catalog_ids_enabled["$__catalog_ids_id"]=1
  done
}

# Checks whether a procedure is enabled by the queue and its requirements.
catalog_is_enabled() {
  local id
  local -a enabled=()
  catalog_procedure_ids enabled
  for id in "${enabled[@]}"; do
    [[ "$id" == "$1" ]] && return 0
  done
  return 1
}

# Returns the action handler registered for a procedure.
catalog_handler() {
  printf -v "$1" '%s' "${_CATALOG_PROCEDURE_HANDLER[$2]}"
}

# Returns the optional direct-output handler for a procedure.
catalog_finish_handler() {
  printf -v "$1" '%s' "${_CATALOG_PROCEDURE_FINISH_HANDLER[$2]}"
}

# Returns the installed-package probe registered for a procedure.
catalog_installed_probe() {
  printf -v "$1" '%s' "${_CATALOG_PROCEDURE_INSTALLED_PROBE[$2]:-}"
}

# Returns the optional package-defaults handler registered for a procedure.
catalog_defaults_handler() {
  printf -v "$1" '%s' "${_CATALOG_PROCEDURE_DEFAULTS_HANDLER[$2]:-}"
}

# Returns the procedure ID required by another procedure, if any.
catalog_requirement() {
  printf -v "$1" '%s' "${_CATALOG_PROCEDURE_REQUIREMENT[$2]}"
}

# Returns whether a procedure requires root privileges on a platform.
catalog_requires_root() {
  local platforms=" ${_CATALOG_PROCEDURE_REQUIRES_ROOT[$2]:-} "

  if [[ "$platforms" == *" ${3} "* ]]; then
    printf -v "$1" '%s' yes
  else
    printf -v "$1" '%s' no
  fi
}

# Copies a procedure's selectable flag into the caller-provided variable.
catalog_is_selectable() {
  printf -v "$1" '%s' "${_CATALOG_PROCEDURE_SELECTABLE[$2]:-no}"
}

# Checks whether a procedure supports the requested platform family.
catalog_is_available() {
  local id="$1"
  local platform="$2"
  local platforms=" ${_CATALOG_PROCEDURE_PLATFORMS[$id]} "

  [[ "$platforms" == *" ${platform} "* ]]
}

# Resolves @distribution anywhere in a package group or category reference.
_catalog_resolve_package_reference() {
  local result_name="$1"
  local reference="$2"
  local platform="$3"
  local source="${reference%%:*}"
  local group="${reference#*:}"

  group="${group//@distribution/$platform}"

  printf -v "$result_name" '%s' "${source}:${group}"
}

# Maps one resolved reference to the package group keys it stands for. A
# category expands to its members in declaration order, a group to itself.
# The context names the declaration being reported in error messages.
_catalog_reference_group_keys() {
  local -n result_ref="$1"
  local key="$2"
  local context="${3:-Package set}"
  local member
  local member_key

  result_ref=()

  if [[ -v "_CATALOG_PACKAGE_CATEGORY_REFS[$key]" ]]; then
    for member in ${_CATALOG_PACKAGE_CATEGORY_REFS[$key]}; do
      member_key="${key%%:*}:${member}"
      if [[ ! -v "_CATALOG_PACKAGE_GROUPS[$member_key]" ]]; then
        printf '%s references an unknown package group: %s\n' \
          "$context" "$member_key" >&2
        result_ref=()
        return 1
      fi
      result_ref+=("$member_key")
    done
    return 0
  fi

  if [[ -v "_CATALOG_PACKAGE_GROUPS[$key]" ]]; then
    result_ref=("$key")
    return 0
  fi

  printf '%s references an unknown package group: %s\n' "$context" "$key" >&2
  return 1
}

# Reads one resolved package group into a caller-owned array.
_catalog_group_packages() {
  local -n __catalog_group_result="$1"
  local __catalog_group_key="$2"
  __catalog_group_result=()
  read -r -a __catalog_group_result <<< "${_CATALOG_PACKAGE_GROUPS[$__catalog_group_key]}"
}

# Expands references in declaration order, without de-duplicating packages.
catalog_packages() {
  local -n __catalog_packages_result="$1"
  local __catalog_packages_id="$2" __catalog_packages_platform="$3"
  local __catalog_packages_source="${4:-}"
  local __catalog_packages_reference __catalog_packages_key __catalog_packages_group
  local -a __catalog_packages_groups=() __catalog_packages_items=() __catalog_packages_refs=()
  local __catalog_packages_matched=no

  __catalog_packages_result=()
  _catalog_package_references __catalog_packages_refs "$__catalog_packages_id" "$__catalog_packages_platform"
  for __catalog_packages_reference in "${__catalog_packages_refs[@]}"; do
    if [[ -n "$__catalog_packages_source" && "${__catalog_packages_reference%%:*}" != "$__catalog_packages_source" ]]; then
      continue
    fi
    _catalog_resolve_package_reference __catalog_packages_key "$__catalog_packages_reference" "$__catalog_packages_platform"
    _catalog_reference_group_keys __catalog_packages_groups "$__catalog_packages_key" "Procedure $__catalog_packages_id" || return
    for __catalog_packages_group in "${__catalog_packages_groups[@]}"; do
      _catalog_group_packages __catalog_packages_items "$__catalog_packages_group"
      __catalog_packages_result+=("${__catalog_packages_items[@]}")
    done
    __catalog_packages_matched=yes
  done
  if [[ -n "$__catalog_packages_source" && "$__catalog_packages_matched" == no ]]; then
    printf 'Procedure %s has no package group for source: %s\n' \
      "$__catalog_packages_id" "$__catalog_packages_source" >&2
    return 1
  fi
}

# Projects references to g/i value rows in the same order as catalog_packages.
# An optional sixth output provides parallel display labels with aliases.
# Consecutive loose groups share Other; categories end that run. Without any
# category, only item rows are emitted. Headings are presentation data only.
catalog_package_rows() {
  local -n __catalog_rows_result="$1" __catalog_rows_kinds="$2"
  local __catalog_rows_id="$3" __catalog_rows_platform="$4" __catalog_rows_source="${5:-}"
  local __catalog_rows_reference __catalog_rows_key __catalog_rows_group __catalog_rows_item
  local __catalog_rows_other __catalog_rows_has_category=no __catalog_rows_other_open=no
  local __catalog_rows_matched=no
  local -a __catalog_rows_groups=() __catalog_rows_items=() __catalog_rows_refs=()
  # Optional sixth output carries labels parallel to the unchanged value rows.
  if [[ -n "${6:-}" ]]; then
    local -n __catalog_rows_labels="$6"
    __catalog_rows_labels=()
  fi

  __catalog_rows_result=(); __catalog_rows_kinds=()
  _catalog_package_references __catalog_rows_refs "$__catalog_rows_id" "$__catalog_rows_platform"
  for __catalog_rows_reference in "${__catalog_rows_refs[@]}"; do
    [[ -z "$__catalog_rows_source" || "${__catalog_rows_reference%%:*}" == "$__catalog_rows_source" ]] || continue
    _catalog_resolve_package_reference __catalog_rows_key "$__catalog_rows_reference" "$__catalog_rows_platform"
    if [[ -v "_CATALOG_PACKAGE_CATEGORY_LABELS[$__catalog_rows_key]" ]]; then
      __catalog_rows_has_category=yes
      break
    fi
  done
  for __catalog_rows_reference in "${__catalog_rows_refs[@]}"; do
    [[ -z "$__catalog_rows_source" || "${__catalog_rows_reference%%:*}" == "$__catalog_rows_source" ]] || continue
    _catalog_resolve_package_reference __catalog_rows_key "$__catalog_rows_reference" "$__catalog_rows_platform"
    _catalog_reference_group_keys __catalog_rows_groups "$__catalog_rows_key" "Procedure $__catalog_rows_id" || return
    __catalog_rows_matched=yes
    if [[ -v "_CATALOG_PACKAGE_CATEGORY_LABELS[$__catalog_rows_key]" ]]; then
      __catalog_rows_result+=("${_CATALOG_PACKAGE_CATEGORY_LABELS[$__catalog_rows_key]}")
      if [[ -n "${6:-}" ]]; then
        __catalog_rows_labels+=("${_CATALOG_PACKAGE_CATEGORY_LABELS[$__catalog_rows_key]}")
      fi
      __catalog_rows_kinds+=(g)
      __catalog_rows_other_open=no
    elif [[ "$__catalog_rows_has_category" == yes && "$__catalog_rows_other_open" == no ]]; then
      message_format __catalog_rows_other package_category_other || return
      __catalog_rows_result+=("$__catalog_rows_other")
      if [[ -n "${6:-}" ]]; then __catalog_rows_labels+=("$__catalog_rows_other"); fi
      __catalog_rows_kinds+=(g)
      __catalog_rows_other_open=yes
    fi
    for __catalog_rows_group in "${__catalog_rows_groups[@]}"; do
      _catalog_group_packages __catalog_rows_items "$__catalog_rows_group"
      for __catalog_rows_item in "${__catalog_rows_items[@]}"; do
        __catalog_rows_result+=("$__catalog_rows_item")
        if [[ -n "${6:-}" ]]; then
          __catalog_rows_labels+=("${_CATALOG_PACKAGE_ALIASES[${__catalog_rows_group%%:*}:$__catalog_rows_item]:-$__catalog_rows_item}")
        fi
        __catalog_rows_kinds+=(i)
      done
    done
  done
  if [[ -n "$__catalog_rows_source" && "$__catalog_rows_matched" == no ]]; then
    printf 'Procedure %s has no package group for source: %s\n' \
      "$__catalog_rows_id" "$__catalog_rows_source" >&2
    return 1
  fi
  if ((${#__catalog_rows_result[@]} == 0)); then
    printf 'Procedure %s resolved to an empty package selection.\n' "$__catalog_rows_id" >&2
    return 1
  fi
}

# Verifies that all required message keys exist for one procedure.
_catalog_validate_messages() {
  local id="$1"
  local key

  for key in question label description; do
    if ! message_exists "procedure.${id}.${key}"; then
      printf 'Procedure %s has no %s message.\n' "$id" "$key" >&2
      return 1
    fi
  done
}

# Verifies that every package reference points to an existing group or category.
_catalog_validate_package_references() {
  local id="$1"
  local reference
  local platform
  local key
  local scoped_key scoped_platform
  local -a group_keys=()

  for reference in ${_CATALOG_PROCEDURE_PACKAGE_REFS[$id]}; do
    if [[ "${reference#*:}" == *'@distribution'* ]]; then
      for platform in ${_CATALOG_PROCEDURE_PLATFORMS[$id]}; do
        _catalog_resolve_package_reference key "$reference" "$platform"
        _catalog_reference_group_keys group_keys "$key" "Procedure $id" || return 1
      done
    else
      _catalog_resolve_package_reference key "$reference" ""
      _catalog_reference_group_keys group_keys "$key" "Procedure $id" || return 1
    fi
  done
  for platform in ${_CATALOG_PROCEDURE_PLATFORMS[$id]}; do
    for reference in ${_CATALOG_PROCEDURE_PLATFORM_PACKAGE_REFS[$id:$platform]:-}; do
      _catalog_resolve_package_reference key "$reference" "$platform"
      _catalog_reference_group_keys group_keys "$key" "Procedure $id" || return 1
    done
  done
  for scoped_key in "${!_CATALOG_PROCEDURE_PLATFORM_PACKAGE_REFS[@]}"; do
    [[ "${scoped_key%%:*}" == "$id" ]] || continue
    scoped_platform="${scoped_key#*:}"
    if ! catalog_is_available "$id" "$scoped_platform"; then
      printf 'Procedure %s has package groups for unsupported platform: %s\n' "$id" "$scoped_platform" >&2
      return 1
    fi
  done
}

# Validates optional function references; the main handler is required separately.
_catalog_validate_function() {
  local id="$1" role="$2" function_name="$3"
  [[ -n "$function_name" ]] || return 0
  if [[ ! "$function_name" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || ! declare -F "$function_name" >/dev/null; then
    printf 'Procedure %s references an unknown %s: %s\n' "$id" "$role" "$function_name" >&2
    return 1
  fi
}

# Validates the complete catalog before the questionnaire starts.
catalog_validate() {
  local id
  local handler
  local requirement
  local platform
  local key source package name kind target group packages needs

  if [[ "$_CATALOG_PACKAGE_POST_INSTALL_INVALID" == yes ]]; then
    printf 'Invalid package post-install declarations.\n' >&2
    return 1
  fi

  if ((${#_CATALOG_PROCEDURE_IDS[@]} == 0)); then
    printf 'No setup procedures were declared.\n' >&2
    return 1
  fi

  for id in "${_CATALOG_PROCEDURE_IDS[@]}"; do
    handler="${_CATALOG_PROCEDURE_HANDLER[$id]}"
    requirement="${_CATALOG_PROCEDURE_REQUIREMENT[$id]}"

    if [[ ! "$id" =~ ^[a-z][a-z0-9_]*$ ]]; then
      printf 'Invalid procedure ID: %s\n' "$id" >&2
      return 1
    fi
    if [[ -z "$handler" ]]; then
      printf 'Invalid handler for procedure %s: %s\n' "$id" "$handler" >&2
      return 1
    fi
    _catalog_validate_function "$id" handler "$handler" || return
    _catalog_validate_function "$id" 'finish handler' "${_CATALOG_PROCEDURE_FINISH_HANDLER[$id]}" || return
    if [[ -z "${_CATALOG_PROCEDURE_PLATFORMS[$id]}" ]]; then
      printf 'Procedure %s has no supported platforms.\n' "$id" >&2
      return 1
    fi
    if [[ -n "$requirement" && ! -v "_CATALOG_PROCEDURE_HANDLER[$requirement]" ]]; then
      printf 'Procedure %s requires an unknown procedure: %s\n' \
        "$id" "$requirement" >&2
      return 1
    fi
    for platform in ${_CATALOG_PROCEDURE_REQUIRES_ROOT[$id]}; do
      if ! catalog_is_available "$id" "$platform"; then
        printf 'Procedure %s requires root on unsupported platform: %s\n' \
          "$id" "$platform" >&2
        return 1
      fi
    done
    if [[ "${_CATALOG_PROCEDURE_SELECTABLE[$id]}" != "yes" && \
      "${_CATALOG_PROCEDURE_SELECTABLE[$id]}" != "no" ]]; then
      printf 'Procedure %s has an invalid selectable flag.\n' "$id" >&2
      return 1
    fi
    _catalog_validate_function "$id" 'defaults handler' "${_CATALOG_PROCEDURE_DEFAULTS_HANDLER[$id]}" || return
    _catalog_validate_function "$id" 'ready probe' "${_CATALOG_PROCEDURE_READY_PROBE[$id]:-}" || return
    _catalog_validate_function "$id" 'installed probe' "${_CATALOG_PROCEDURE_INSTALLED_PROBE[$id]}" || return

    _catalog_validate_messages "$id" || return
    _catalog_validate_package_references "$id" || return
  done

  for key in "${!_CATALOG_NATIVE_REQUIREMENTS[@]}"; do
    platform="${key#*:}"
    kind="${_CATALOG_NATIVE_REQUIREMENTS[$key]%%:*}"
    target="${_CATALOG_NATIVE_REQUIREMENTS[$key]#*:}"
    if [[ ! "$key" =~ ^[A-Z][A-Z0-9_]*:(arch|debian|fedora)$ ||
      ! "$kind" =~ ^(package|group)$ || ! "$target" =~ ^[a-zA-Z0-9][a-zA-Z0-9._+-]*$ ]]; then
      printf 'Invalid native requirement: %s\n' "$key" >&2
      return 1
    fi
  done
  for key in "${!_CATALOG_PACKAGE_POST_INSTALL[@]}"; do
    source="${key%%:*}"; package="${key#*:}"; group=no
    for id in "${!_CATALOG_PACKAGE_GROUPS[@]}"; do
      [[ "${id%%:*}" == "$source" ]] || continue
      packages=" ${_CATALOG_PACKAGE_GROUPS[$id]} "
      [[ "$packages" == *" $package "* ]] && group=yes
    done
    if [[ "$group" != yes ]]; then
      printf 'Unknown package post-install action: %s\n' "$key" >&2
      return 1
    fi
  done
  for key in "${!_CATALOG_PACKAGE_NEEDS[@]}"; do
    source="${key%%:*}"; package="${key#*:}"
    needs="${_CATALOG_PACKAGE_NEEDS[$key]}"
    group=no
    for id in "${!_CATALOG_PACKAGE_GROUPS[@]}"; do
      [[ "${id%%:*}" == "$source" ]] || continue
      packages=" ${_CATALOG_PACKAGE_GROUPS[$id]} "
      [[ "$packages" == *" $package "* ]] && group=yes
    done
    if [[ "$group" != yes || -z "$needs" ]]; then
      printf 'Invalid package requirement: %s -> %s\n' "$key" "$needs" >&2
      return 1
    fi
    for name in $needs; do
      if [[ ! -v "_CATALOG_NATIVE_REQUIREMENTS[$name:arch]" &&
        ! -v "_CATALOG_NATIVE_REQUIREMENTS[$name:debian]" &&
        ! -v "_CATALOG_NATIVE_REQUIREMENTS[$name:fedora]" ]]; then
        printf 'Invalid package requirement: %s -> %s\n' "$key" "$name" >&2
        return 1
      fi
    done
  done
  for id in "${!_CATALOG_PROCEDURE_NEEDS[@]}"; do
    needs="${_CATALOG_PROCEDURE_NEEDS[$id]}"
    if [[ ! -v "_CATALOG_PROCEDURE_HANDLER[$id]" || -z "$needs" ]]; then
      printf 'Invalid procedure requirement: %s -> %s\n' "$id" "$needs" >&2
      return 1
    fi
    for name in $needs; do
      if [[ ! -v "_CATALOG_NATIVE_REQUIREMENTS[$name:arch]" &&
        ! -v "_CATALOG_NATIVE_REQUIREMENTS[$name:debian]" &&
        ! -v "_CATALOG_NATIVE_REQUIREMENTS[$name:fedora]" ]]; then
        printf 'Invalid procedure requirement: %s -> %s\n' "$id" "$name" >&2
        return 1
      fi
    done
  done

  _catalog_validate_order
}

# Rejects unknown IDs, duplicates and requirements placed after their dependants.
# Missing queue entries disable their dependants instead of enabling them.
_catalog_validate_order() {
  local id requirement
  local -A queued=() seen=()

  for id in "${_CATALOG_PROCEDURE_ORDER[@]}"; do
    if [[ ! "$id" =~ ^[a-z][a-z0-9_]*$ || ! -v "_CATALOG_PROCEDURE_HANDLER[$id]" ]]; then
      printf 'Procedure order references an unknown procedure: %s\n' "$id" >&2
      return 1
    fi
    if [[ -v "queued[$id]" ]]; then
      printf 'Procedure order contains a duplicate: %s\n' "$id" >&2
      return 1
    fi
    queued["$id"]=1
  done

  for id in "${_CATALOG_PROCEDURE_ORDER[@]}"; do
    requirement="${_CATALOG_PROCEDURE_REQUIREMENT[$id]}"
    if [[ -n "$requirement" && -v "queued[$requirement]" && ! -v "seen[$requirement]" ]]; then
      printf 'Procedure order must place %s before %s.\n' "$requirement" "$id" >&2
      return 1
    fi
    seen["$id"]=1
  done
}
