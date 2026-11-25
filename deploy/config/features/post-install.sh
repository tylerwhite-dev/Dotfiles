#!/usr/bin/env bash

# Configures Git LFS for future repositories owned by the current user.
action_post_install() {
  local git_lfs_command

  executor_resolve_command git_lfs_command git-lfs || return
  executor_run "$git_lfs_command" install --global --skip-repo
}

procedure_define post_install
procedure_handler post_install action_post_install
procedure_platforms post_install arch debian fedora macos
message_define procedure.post_install.question "Apply post-install configuration?"
message_define procedure.post_install.label "Apply post-install configuration"
message_define procedure.post_install.description \
  "Configure Git LFS for the current user. Git LFS must already be installed."
