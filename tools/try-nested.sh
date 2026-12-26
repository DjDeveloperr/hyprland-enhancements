#!/usr/bin/env bash
# Compare the patched renderer inside a Wayland window. Never claim a real seat.
set -euo pipefail
binary=$(realpath "${1:?Usage: try-nested.sh /path/to/patched/Hyprland}")
[[ -x $binary ]] || { echo "Not executable: $binary" >&2; exit 1; }
command -v foot >/dev/null || { echo 'This preview requires foot.' >&2; exit 1; }
parent=${WAYLAND_DISPLAY:?Launch from a running Wayland session}
[[ $parent == /* ]] || parent=$XDG_RUNTIME_DIR/$parent
[[ -S $parent ]] || { echo 'Parent Wayland socket not found.' >&2; exit 1; }
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# Hyprland appends its instance ID and IPC filenames to this path (sun_path is 108 bytes).
run=$(mktemp -d /tmp/he.XXXXXX)
echo "Preview runtime: $run"
trap 'rm -rf "$run"' EXIT
cat >"$run/sample" <<'SAMPLE'

  Hyprland   /   133% fractional scaling

  1  Native       2  Catmull-Rom (default)
  3  Lanczos 2    4  Mitchell       Esc  Exit

  Compare thin strokes, diagonals, and counters.
  The quick brown fox jumps over the lazy dog.
  Il1|  O0Q  8B  rn m  @%&  ()[]{}  /\  <>  !=
  0123456789  abcdefghijklmnopqrstuvwxyz

  const ratio = width / logicalWidth;
  for (auto& glyph : line) draw(glyph, x, y);
SAMPLE

# Use only a private (nonexistent) seatd socket. Do not import desktop services,
# monitor profiles, plugins or the parent compositor's IPC namespace.
cd "$run"
env -i PATH="$PATH" HOME="$run" XDG_RUNTIME_DIR="$run" WAYLAND_DISPLAY="$parent" \
  LANG=C.UTF-8 GSETTINGS_BACKEND=memory LIBSEAT_BACKEND=seatd SEATD_SOCK="$run/seatd.sock" AQ_DRM_DEVICES=/dev/null \
  HYPRLAND_NO_SD_VARS=1 HYPRLAND_NO_SD_NOTIFY=1 HYPRLAND_NO_SD_TARGET=1 \
  "$binary" --config "$here/preview.lua"
