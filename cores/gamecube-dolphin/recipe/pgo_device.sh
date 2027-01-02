#!/bin/sh
# Collect a fresh GCC profile on the handheld. BusyBox sh. No Python required.
#   pgo_device.sh CORE DOL OUTDIR [FRONTEND]
# CORE is the generate build. The device runner backs up the installed PNGC
# core and copies this build onto
# Roms/.card2/.emulators/cores/dolphin_libretro.so, then restores the original.
# The generate build must have been made with -fprofile-generate. This script
# sets GCOV_PREFIX so .gcda files land on the card, then the host copies them
# back for -fprofile-use.
set -eu
CORE=${1:-}
DOL=${2:-}
OUT=${3:-}
FRONTEND=${4:-${PNGC_FRONTEND:-auto}}
if [ -z "$CORE" ]; then
	for c in \
		/mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_libretro.so \
		/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so
	do
		[ -f "$c" ] && CORE=$c && break
	done
fi
if [ -z "$CORE" ] || [ -z "$DOL" ] || [ -z "$OUT" ]; then
	echo "usage: pgo_device.sh CORE DOL OUTDIR [FRONTEND]" >&2
	exit 2
fi
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$OUT/gcda"
GCOV_PREFIX="$OUT/gcda"
GCOV_PREFIX_STRIP=99
export GCOV_PREFIX GCOV_PREFIX_STRIP
PNGC_REPS=1
PNGC_WARMUP=0
PNGC_BENCH=0
export PNGC_REPS PNGC_WARMUP PNGC_BENCH
sh "$HERE/../benchmark-runner/pngc_device.sh" pgo-collect "$CORE" "$DOL" "$OUT" "$FRONTEND"
echo "copy $OUT/gcda back to the build machine and run PNGC_PGO=use"
echo "PART builds, if used, are extra DOLs listed in PNGC_PGO_PARTS"
if [ -n "${PNGC_PGO_PARTS:-}" ] && [ -f "$PNGC_PGO_PARTS" ]; then
	while IFS= read -r part || [ -n "$part" ]; do
		[ -z "$part" ] && continue
		[ -f "$part" ] || continue
		sh "$HERE/../benchmark-runner/pngc_device.sh" pgo-collect "$CORE" "$part" "$OUT/part-$(basename "$part")" "$FRONTEND"
	done < "$PNGC_PGO_PARTS"
fi
