#!/usr/bin/env bash
# Install/update these profiles (filament + printer) in PrusaSlicer (macOS / Linux / Git Bash).
#
#   ./sync.sh                  # auto-detect the PrusaSlicer data dir
#   ./sync.sh /path/to/datadir # custom data dir
#   DRY_RUN=1 ./sync.sh        # show what would change
#
# Profiles this script installed earlier but that are no longer in the repo are
# removed (tracked in .filament-profiles-manifest). Your own profiles are never touched.
# Restart PrusaSlicer afterwards.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"

datadir="${1:-}"
if [ -z "$datadir" ]; then
  for d in \
    "${APPDATA:+$APPDATA/PrusaSlicer}" \
    "$HOME/Library/Application Support/PrusaSlicer" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/PrusaSlicer" \
    "$HOME/.var/app/com.prusa3d.PrusaSlicer/config/PrusaSlicer" \
    "$HOME/.PrusaSlicer"; do
    if [ -n "$d" ] && [ -d "$d" ]; then datadir="$d"; break; fi
  done
fi
[ -n "$datadir" ] && [ -d "$datadir" ] || { echo "PrusaSlicer data dir not found; run PrusaSlicer once or pass it as an argument" >&2; exit 1; }

run() { if [ -n "${DRY_RUN:-}" ]; then echo "would: $*"; else "$@"; fi; }

# sync_folder <kind> <srcdir>... : copy <srcdir>/*.ini into $datadir/<kind>
sync_folder() {
  local kind="$1"; shift
  local dest="$datadir/$kind" manifest="$datadir/$kind/.filament-profiles-manifest"
  run mkdir -p "$dest"
  local added=0 updated=0 same=0 removed=0 current=() f name
  for src in "$@"; do
    for f in "$here/$src"/*.ini; do
      [ -e "$f" ] || continue
      name="$(basename "$f")"; current+=("$name")
      if [ ! -e "$dest/$name" ]; then added=$((added+1))
      elif cmp -s "$f" "$dest/$name"; then same=$((same+1)); continue
      else updated=$((updated+1)); fi
      run cp "$f" "$dest/$name"
    done
  done
  if [ -f "$manifest" ]; then
    while IFS= read -r name; do
      name="${name%$''}"
      [ -n "$name" ] || continue
      keep=0; for c in "${current[@]}"; do [ "$c" = "$name" ] && { keep=1; break; }; done
      if [ $keep = 0 ] && [ -e "$dest/$name" ]; then run rm "$dest/$name"; removed=$((removed+1)); fi
    done < "$manifest"
  fi
  [ -n "${DRY_RUN:-}" ] || printf '%s
' "${current[@]}" | sort > "$manifest"
  echo "PrusaSlicer $kind dir: $dest -- added $added, updated $updated, unchanged $same, removed $removed"
}

sync_folder filament filament hand-built
sync_folder printer printer
echo "Restart PrusaSlicer to load them."
