#!/bin/sh
# NextUI tool pak. Automated PNGC / PurMark runs on this BaseOS + NextUI card.
# Launches minarch the same way the firmware does. Does not replace NGC.pak.

set -eu

PAK=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ -n "${SDCARD_PATH:-}" ] && [ -d "$SDCARD_PATH" ]; then
	SD=$SDCARD_PATH
elif [ -d /mnt/SDCARD ]; then
	SD=/mnt/SDCARD
else
	SD=/mnt/sdcard
fi
OUT=${PNGC_OUT:-$SD/pngc-bench}
CORE=${PNGC_CORE:-}
DOL=${PNGC_DOL:-}

if [ -z "$CORE" ]; then
	for c in \
		"$SD/Roms/.card2/.emulators/cores/dolphin_libretro.so" \
		"/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so" \
		"$PAK/dolphin_libretro.so"
	do
		[ -f "$c" ] && CORE=$c && break
	done
fi
if [ -z "$DOL" ]; then
	for d in \
		"$SD/pngc/GameCube Benchmark.dol" \
		"$SD/Roms/.card2/GameCube Benchmark.dol" \
		"$1"
	do
		[ -n "$d" ] && [ -f "$d" ] && DOL=$d && break
	done
fi

if [ -z "$CORE" ] || [ -z "$DOL" ]; then
	echo "PNGC Bench: need $SD/Roms/.card2/.emulators/cores/dolphin_libretro.so and a PurMark DOL" >&2
	exit 2
fi

RUNNER="$PAK/pngc_device.sh"
[ -f "$RUNNER" ] || RUNNER="$PAK/../benchmark-runner/pngc_device.sh"
ROLLBACK="$PAK/pngc_rollback.sh"
[ -f "$ROLLBACK" ] || ROLLBACK="$PAK/../benchmark-runner/pngc_rollback.sh"

mkdir -p "$OUT"
if [ -f "$ROLLBACK" ]; then
	sh "$ROLLBACK" snapshot "$CORE" "$OUT" "$SD" || true
fi

# This firmware already runs Dolphin in minarch. Keep RetroArch available with PNGC_FRONTEND=retroarch.
PNGC_FRONTEND=${PNGC_FRONTEND:-minarch}
PNGC_SAVE_ROOT=${PNGC_SAVE_ROOT:-$OUT/isolated-saves}
export PNGC_FRONTEND PNGC_SAVE_ROOT SDCARD_PATH="$SD"

MODE=${PNGC_MODE:-opt-matrix}
sh "$RUNNER" "$MODE" "$CORE" "$DOL" "$OUT" "$PNGC_FRONTEND"
echo "PNGC Bench finished. Results in $OUT"
echo "SAME RUN CHECK files are named *.checksum. Expected DF72F8B4."
echo "info.txt on this card lists no Python. Collection is the BusyBox text and checksum files."
