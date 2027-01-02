#!/bin/sh
# Sample launcher matching the handheld's minarch start line.
# The installed pak is /mnt/sdcard/Emus/h700/NGC.pak. Snapshot it before replacing.
# Core on the card: /mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so

set -eu

if [ -n "${SDCARD_PATH:-}" ] && [ -d "$SDCARD_PATH" ]; then
	SD=$SDCARD_PATH
elif [ -d /mnt/SDCARD ]; then
	SD=/mnt/SDCARD
else
	SD=/mnt/sdcard
fi
ROM=${1:-}
CORE=${PNGC_CORE:-$SD/Roms/.card2/.emulators/cores/dolphin_libretro.so}
LD="$SD/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1"
LIBPATH="$SD/.userdata/shared/runtime/glibc-2.39:$SD/.system/h700/lib:/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu"
MA="$SD/.system/h700/bin/minarch.elf"
LOG="$SD/.userdata/h700/logs/NGC.txt"

if [ -f "$SD/Emus/h700/NGC.pak/pngc-override.cfg" ]; then
	PNGC_OVERRIDE_FILE="$SD/Emus/h700/NGC.pak/pngc-override.cfg"
	export PNGC_OVERRIDE_FILE
fi

"$LD" --argv0 minarch.elf --library-path "$LIBPATH" "$MA" "$CORE" "$ROM" > "$LOG" 2>&1
