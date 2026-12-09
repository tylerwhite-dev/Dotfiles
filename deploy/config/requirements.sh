#!/usr/bin/env bash

# Native targets for named package and procedure requirements.
requirement_define NATIVE_BUILD_TOOLS arch package base-devel
requirement_define NATIVE_BUILD_TOOLS debian package build-essential
requirement_define NATIVE_BUILD_TOOLS fedora group development-tools

# Linux sandbox dependencies for pi-permission-modes.
requirement_define PI_SANDBOX_BUBBLEWRAP arch package bubblewrap
requirement_define PI_SANDBOX_BUBBLEWRAP debian package bubblewrap
requirement_define PI_SANDBOX_BUBBLEWRAP fedora package bubblewrap
requirement_define PI_SANDBOX_SOCAT arch package socat
requirement_define PI_SANDBOX_SOCAT debian package socat
requirement_define PI_SANDBOX_SOCAT fedora package socat
requirement_define PI_SANDBOX_RIPGREP arch package ripgrep
requirement_define PI_SANDBOX_RIPGREP debian package ripgrep
requirement_define PI_SANDBOX_RIPGREP fedora package ripgrep
