#!/bin/sh
# Optional PNGC Vulkan launcher. POSIX sh.
# The default GLES core stays dolphin_libretro.so at the path in the device log.
# This script starts the separate dolphin_vulkan_libretro.so and falls back to
# that GLES core. It does not rename or replace dolphin_libretro.so, and it
# does not edit Emus/h700/NGC.pak.
#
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
# Logged card path first. dolphin_libretro.so is the PNGC H700 GLES core.
if [ -z "$GLES_CORE" ]; then
	for c in \
		/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so \
		/mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_libretro.so \
		"${CORES_PATH:-}/dolphin_libretro.so" \
		"$HERE/dolphin_libretro.so" "$HERE/../dolphin_libretro.so"; do
		[ -n "$c" ] && [ -f "$c" ] && GLES_CORE=$c && break
	done
fi
if [ -z "$VK_CORE" ]; then
	for c in \
		/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so \
		/mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so \
		"$HERE/dolphin_vulkan_libretro.so" "$HERE/../dolphin_vulkan_libretro.so"; do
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

# Public NextUI takes the tag from the ROM folder, and the core name from the
# .so file. dolphin_vulkan_libretro.so becomes core name dolphin_vulkan.
rom_tag() {
	dir=$(dirname "$1")
	base=$(basename "$dir")
	case "$base" in
	*\(*\))
		tag=${base##*\(}
		tag=${tag%%\)*}
		echo "$tag"
		;;
	*)
		echo "$base"
		;;
	esac
}

# The Vulkan build still defaults dolphin_gfx_backend to gles. Selecting the
# separate .so is not enough unless this pak writes vulkan into that core's
# minarch config. The GLES core has no such option and is not touched.
select_vulkan_option() {
	[ -n "$ROM" ] || return 0
	tag=$(rom_tag "$ROM")
	[ -n "$tag" ] || return 0
	for base in /mnt/sdcard/.userdata/h700 /mnt/SDCARD/.userdata/h700; do
		[ -d "$base" ] || continue
		cfgdir="$base/${tag}-dolphin_vulkan"
		mkdir -p "$cfgdir"
		cfg="$cfgdir/minarch.cfg"
		tmp="$cfg.pngc-vulkan.tmp"
		if [ -f "$cfg" ]; then
			grep -v '^dolphin_gfx_backend = ' "$cfg" > "$tmp" || true
		else
			: > "$tmp"
		fi
		echo "dolphin_gfx_backend = vulkan" >> "$tmp"
		mv "$tmp" "$cfg"
		echo "PNGC launch: set dolphin_gfx_backend=vulkan in $cfg" >> "$LOG"
		return 0
	done
}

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
	echo "PNGC launch: GLES core stays $GLES_CORE" >> "$LOG"
	select_vulkan_option
	# The Vulkan core falls back to GLES itself if the frontend has no Vulkan context.
	if run_minarch "$VK_CORE" "$ROM" >> "$LOG" 2>&1; then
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
