# A child shell can inherit all six values from the session.
if [ -n "${DISPLAY:-}" ] && [ -n "${DISPLAY_LOW_DENSITY:-}" ] &&
   [ -n "${WAYLAND_DISPLAY:-}" ] && [ -n "${WAYLAND_DISPLAY_LOW_DENSITY:-}" ] &&
   [ -n "${XCURSOR_SIZE:-}" ] && [ -n "${XCURSOR_SIZE_LOW_DENSITY:-}" ]; then
  return 0
fi

# A login can start before the user manager.
if [ -z "${XDG_RUNTIME_DIR:-}" ] || [ ! -S "$XDG_RUNTIME_DIR/bus" ]; then
  return 0
fi

_crostini_import_display() {
  local settings line
  settings=$(systemctl --user show-environment) || return 0
  case "
$settings" in
    *"
SOMMELIER_VERSION="*) ;;
    *) return 0 ;;
  esac

  # Keep values that the caller set. Never execute manager output.
  while IFS= read -r line; do
    case "$line" in
      DISPLAY=*) [ -n "${DISPLAY:-}" ] || export "${line?}" ;;
      DISPLAY_LOW_DENSITY=*) [ -n "${DISPLAY_LOW_DENSITY:-}" ] || export "${line?}" ;;
      WAYLAND_DISPLAY=*) [ -n "${WAYLAND_DISPLAY:-}" ] || export "${line?}" ;;
      WAYLAND_DISPLAY_LOW_DENSITY=*) [ -n "${WAYLAND_DISPLAY_LOW_DENSITY:-}" ] || export "${line?}" ;;
      XCURSOR_SIZE=*) [ -n "${XCURSOR_SIZE:-}" ] || export "${line?}" ;;
      XCURSOR_SIZE_LOW_DENSITY=*) [ -n "${XCURSOR_SIZE_LOW_DENSITY:-}" ] || export "${line?}" ;;
    esac
  done <<EOF_ENV
$settings
EOF_ENV
}
_crostini_import_display
unset -f _crostini_import_display
