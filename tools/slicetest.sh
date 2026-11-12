#!/bin/bash
# Slice tools/tee.stl with every generated profile, on a single-extruder MK4 and
# on the MK4 MMU3, and check PrusaSlicer actually used the requested presets
# (the CLI silently falls back to another preset when one fails to load).
#
#   tools/slicetest.sh            # run after `python gen.py --install`
#   tools/slicetest.sh "Siraya"   # only profiles whose name starts with this
#   PRUSA_CLI=/path/to/prusa-slicer-console tools/slicetest.sh
#
# Expected: every profile "single=OK"; "mmu=OK" except flex / PC-CF profiles,
# which are deliberately incompatible with MMU printers ("mmu=REFUSED").
# @HF0.6 is single-extruder only: there is no stock MK4 MMU3 HF0.6 printer ("mmu=N/A").
set -u
cd "$(dirname "$0")/.."
CLI="${PRUSA_CLI:-/c/Program Files/Prusa3D/PrusaSlicer/prusa-slicer-console.exe}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

test_one() {
  p="$1"
  case "$p" in
    *"@HF0.6")   pr="Original Prusa MK4 Input Shaper HF0.6 nozzle"; mp="";                                     ps="0.25mm SPEED @MK4IS HF0.6";;
    *"@HF0.4")   pr="Original Prusa MK4 Input Shaper HF0.4 nozzle"; mp="Original Prusa MK4 MMU3 HF0.4 nozzle"; ps="0.20mm SPEED @MK4IS HF0.4";;
    *"@MK4 0.6") pr="Original Prusa MK4 Input Shaper 0.6 nozzle";   mp="Original Prusa MK4 MMU3 0.6 nozzle";   ps="0.25mm SPEED @MK4IS 0.6";;
    *"@MK4")     pr="Original Prusa MK4 Input Shaper 0.4 nozzle";   mp="Original Prusa MK4 MMU3 0.4 nozzle";   ps="0.20mm SPEED @MK4IS 0.4";;
    *) echo "$p :: SKIP (unknown variant)"; return;;
  esac
  out=""
  for mode in single mmu; do
    if [ $mode = mmu ] && [ -z "$mp" ]; then out="$out mmu=N/A"; continue; fi
    if [ $mode = single ]; then printer="$pr"; mat="$p"; else printer="$mp"; mat="$p;$p;$p;$p;$p"; fi
    g="$WORK/$RANDOM$RANDOM.gcode"
    log=$("$CLI" --export-gcode --printer-profile "$printer" --print-profile "$ps" --material-profile "$mat" \
          --binary-gcode=0 -o "$g" tools/tee.stl 2>&1)
    if [ -f "$g" ]; then
      fid=$(grep -m1 "^; filament_settings_id = " "$g" | cut -d'"' -f2)
      pid=$(grep -m1 "^; printer_settings_id = " "$g" | cut -d= -f2 | sed 's/^ //')
      if [ "$fid" = "$p" ] && [ "$pid" = "$printer" ]; then out="$out $mode=OK"; else out="$out $mode=FALLBACK[$fid|$pid]"; fi
    elif echo "$log" | grep -q "is not compatible with printer"; then out="$out $mode=REFUSED"
    else out="$out $mode=FAIL"; fi
  done
  echo "$p ::$out"
}
export -f test_one; export CLI WORK

ls filament/"${1:-}"*.ini | sed 's#^filament/##; s#\.ini$##' | tr -d '\r' | tr '\n' '\0' \
  | xargs -0 -P 6 -I{} bash -c 'test_one "$1"' _ {} | sort
