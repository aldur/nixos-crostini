# Copyright 2024 The ChromiumOS Authors
# See third_party/chromiumos-platform2/LICENSE.
# Adapted from chromiumos/platform2 at 051c972a75c15d38c7bab7ac017c7550ca6c24f5.
# shellcheck shell=bash

# A shell can start before the user manager sets the session environment.
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
  export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/${EUID:-$(id -u)}/bus"
fi
if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
  export XDG_RUNTIME_DIR="/run/user/${EUID:-$(id -u)}"
fi
if [ -z "${XDG_SESSION_TYPE:-}" ]; then
  export XDG_SESSION_TYPE=wayland
fi
if [ -z "${USER:-}" ]; then
  export USER="$(id -un)"
fi
