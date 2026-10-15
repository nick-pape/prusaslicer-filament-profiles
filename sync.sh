#!/usr/bin/env bash
# Install/update these filament profiles in PrusaSlicer (macOS / Linux / Git Bash).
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

dest="$datadir/filament"
manifest="$dest/.filament-profiles-manifest"
run() { if [ -n "${DRY_RUN:-}" ]; then echo "would: $*"; else "$@"; fi; }
run mkdir -p "$dest"

added=0; updated=0; same=0; removed=0
current=()
for f in "$here"/filament/*.ini "$here"/hand-built/*.ini; do
  name="$(basename "$f")"; current+=("$name")
  if [ ! -e "$dest/$name" ]; then added=$((added+1))
  elif cmp -s "$f" "$dest/$name"; then same=$((same+1)); continue
  else updated=$((updated+1)); fi
  run cp "$f" "$dest/$name"
done

if [ -f "$manifest" ]; then
  while IFS= read -r name; do
    name="${name%$'\r'}"
    [ -n "$name" ] || continue
    keep=0; for c in "${current[@]}"; do [ "$c" = "$name" ] && { keep=1; break; }; done
    if [ $keep = 0 ] && [ -e "$dest/$name" ]; then run rm "$dest/$name"; removed=$((removed+1)); fi
  done < "$manifest"
fi
[ -n "${DRY_RUN:-}" ] || printf '%s\n' "${current[@]}" | sort > "$manifest"

echo "PrusaSlicer filament dir: $dest"
echo "added $added, updated $updated, unchanged $same, removed $removed. Restart PrusaSlicer to load them."
