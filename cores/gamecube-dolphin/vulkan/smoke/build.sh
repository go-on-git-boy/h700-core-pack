#!/bin/sh
# Cross-build the PNGC Vulkan smoke test for aarch64. Does not run it.
set -eu
HERE=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
OUT=${OUT:-$HERE/pngc_vk_smoke}
CC=${CC:-aarch64-linux-gnu-gcc}
INC=${VULKAN_INCLUDE:-}
if [ -z "$INC" ]; then
	for cand in \
		"$HERE/../../../../build-vulkan/gamecube-dolphin/Externals/Vulkan-Headers/include" \
		"$HERE/../../../../build/gamecube-dolphin/Externals/Vulkan-Headers/include" \
		/tmp/dolphin-src/Externals/Vulkan-Headers/include \
		/usr/include
	do
		if [ -f "$cand/vulkan/vulkan.h" ]; then
			INC=$cand
			break
		fi
	done
fi
if [ -z "$INC" ] || [ ! -f "$INC/vulkan/vulkan.h" ]; then
	echo "Vulkan headers not found. Set VULKAN_INCLUDE." >&2
	exit 1
fi
"$CC" -O2 -mcpu=cortex-a53 -Wall -Wextra -I"$INC" -I"$HERE" \
	-o "$OUT" "$HERE/pngc_vk_smoke.c" -ldl
echo "$OUT"
file "$OUT" 2>/dev/null || true
