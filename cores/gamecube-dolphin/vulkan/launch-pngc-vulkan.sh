#!/bin/sh
# NextUI launch wrapper for the optional PNGC Vulkan core.
# Falls back to the GLES core if the Vulkan core or a hardware ICD is missing.
# Does not edit .system and does not change the GLES pak.
#
# Place beside the cores, or call from Emus/h700/GC.pak/launch.sh.
# Usage: launch-pngc-vulkan.sh ROM
set -eu

ROM=${1:-}
HERE=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
LOGDIR=${LOGS_PATH:-/tmp}
mkdir -p "$LOGDIR"
LOG="$LOGDIR/PNGC-vulkan.txt"

GLES_CORE=${PNGC_GLES_CORE:-}
VK_CORE=${PNGC_VULKAN_CORE:-}
if [ -n "$GLES_CORE" ] && [ ! -f "$GLES_CORE" ]; then
	GLES_CORE=
fi
if [ -n "$VK_CORE" ] && [ ! -f "$VK_CORE" ]; then
	VK_CORE=
fi
if [ -z "$GLES_CORE" ]; then
	for c in "$HERE/dolphin_libretro.so" "$HERE/../dolphin_libretro.so" \
		"${CORES_PATH:-}/dolphin_libretro.so" \
		/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so \
		/mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_libretro.so; do
		[ -f "$c" ] && GLES_CORE=$c && break
	done
fi
if [ -z "$VK_CORE" ]; then
	for c in "$HERE/dolphin_vulkan_libretro.so" "$HERE/../dolphin_vulkan_libretro.so" \
		/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so \
		/mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so; do
		[ -f "$c" ] && VK_CORE=$c && break
	done
fi

MINARCH=${PNGC_MINARCH:-}
if [ -z "$MINARCH" ]; then
	if command -v minarch.elf >/dev/null 2>&1; then
		MINARCH=$(command -v minarch.elf)
	elif [ -x /mnt/SDCARD/.system/h700/bin/minarch.elf ]; then
		MINARCH=/mnt/SDCARD/.system/h700/bin/minarch.elf
	elif [ -x "${SDCARD_PATH:-/mnt/sdcard}/.system/h700/bin/minarch.elf" ]; then
		MINARCH="${SDCARD_PATH:-/mnt/sdcard}/.system/h700/bin/minarch.elf"
	fi
fi

# Device log starts minarch through the glibc 2.39 loader, not the system loader.
run_minarch() {
	core=$1
	rom=$2
	glibc_rt=
	for d in /mnt/SDCARD/.userdata/shared/runtime/glibc-2.39 /mnt/sdcard/.userdata/shared/runtime/glibc-2.39; do
		[ -x "$d/ld-linux-aarch64.so.1" ] && glibc_rt=$d && break
	done
	if [ -n "$glibc_rt" ]; then
		# Device log library path, with the isolated PanVK prefix after glibc 2.39.
		# --library-path replaces LD_LIBRARY_PATH, so the prefix has to be named here.
		panvk_lib=
		for d in /mnt/SDCARD/.userdata/shared/pngc-panvk/lib /mnt/sdcard/.userdata/shared/pngc-panvk/lib; do
			[ -d "$d" ] && panvk_lib=$d && break
		done
		libpath="$glibc_rt"
		[ -n "$panvk_lib" ] && libpath="$libpath:$panvk_lib"
		libpath="$libpath:/mnt/SDCARD/.system/h700/lib:/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu"
		"$glibc_rt/ld-linux-aarch64.so.1" --argv0 minarch.elf --library-path "$libpath" \
			"$MINARCH" "$core" "$rom"
	else
		"$MINARCH" "$core" "$rom"
	fi
}

use_vulkan=0
route=unknown
if [ -f "$HERE/select-vulkan-route.sh" ]; then
	PNGC_ROUTE_DIR=$HERE
	export PNGC_ROUTE_DIR
	# shellcheck disable=SC1091
	route=$(. "$HERE/select-vulkan-route.sh" | tail -n 1)
	# Sourcing in a pipeline would lose the exports, so source again in this shell.
	# shellcheck disable=SC1091
	. "$HERE/select-vulkan-route.sh" >/dev/null
fi
if [ -n "$VK_CORE" ] && [ -f "$VK_CORE" ]; then
	if [ -n "${VK_ICD_FILENAMES:-}${VK_DRIVER_FILES:-}" ]; then
		use_vulkan=1
	elif [ -f /usr/share/vulkan/icd.d/panfrost_icd.aarch64.json ] || [ -e /usr/lib/aarch64-linux-gnu/libvulkan.so.1 ] || [ -e /usr/lib/libvulkan.so.1 ]; then
		use_vulkan=1
	elif [ "$route" = panfrost-drm ] || [ "$route" = mali-kbase ]; then
		# A route was detected, but no ICD is installed yet. The core will fall back to GLES.
		use_vulkan=1
	fi
fi

if [ -z "$MINARCH" ]; then
	echo "minarch.elf not found" > "$LOG"
	exit 1
fi
if [ -z "$ROM" ]; then
	echo "usage: launch-pngc-vulkan.sh ROM" > "$LOG"
	exit 2
fi

HOME=${USERDATA_PATH:-$HOME}
export HOME

if [ "$use_vulkan" = 1 ]; then
	echo "PNGC launch: trying Vulkan core $VK_CORE" > "$LOG"
	# The Vulkan core falls back to GLES itself if the frontend has no Vulkan context.
	# dolphin_gfx_backend is a core option; minarch reads core options from its cfg.
	if run_minarch "$VK_CORE" "$ROM" > "$LOG" 2>&1; then
		exit 0
	fi
	echo "PNGC launch: Vulkan core exited non-zero, falling back to GLES" >> "$LOG"
fi

if [ -z "$GLES_CORE" ] || [ ! -f "$GLES_CORE" ]; then
	echo "GLES core not found" >> "$LOG"
	exit 1
fi
echo "PNGC launch: GLES core $GLES_CORE" >> "$LOG"
run_minarch "$GLES_CORE" "$ROM" >> "$LOG" 2>&1
exit $?
