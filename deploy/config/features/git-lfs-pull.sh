#!/usr/bin/env bash

message_define error.git_lfs_repository_failed \
  "Could not inspect Git LFS files in the repository: %s"
message_define error.git_lfs_pull_failed \
  "Could not download the missing Git LFS repository objects."

# Checks Git LFS in the repository and downloads objects present only as pointers.
action_git_lfs_pull() {
  local platform="$1"
  local repository_dir="$2"
  local git_lfs_command
  local lfs_files
  local line
  local missing=0

  executor_resolve_command git_lfs_command git-lfs || return
  if ! lfs_files="$(cd -- "$repository_dir" && "$git_lfs_command" ls-files 2>&1)"; then
    error_report error.git_lfs_repository_failed "$repository_dir"
    return 1
  fi

  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    if [[ "$line" == *' - '* ]]; then
      missing=1
      break
    fi
  done <<< "$lfs_files"
  ((missing)) || return 0

  if ! (
    cd -- "$repository_dir" || return
    executor_run "$git_lfs_command" pull
  ); then
    error_report error.git_lfs_pull_failed
    return 1
  fi
}

procedure_define git_lfs_pull
procedure_handler git_lfs_pull action_git_lfs_pull
procedure_platforms git_lfs_pull arch debian fedora macos
procedure_requires git_lfs_pull post_install
message_define procedure.git_lfs_pull.question \
  "Download missing Git LFS files for the repository?"
message_define procedure.git_lfs_pull.label \
  "Download Git LFS repository files"
message_define procedure.git_lfs_pull.description \
  "Check Git LFS in the repository and download missing wallpapers and other LFS objects. Git LFS must already be installed."
