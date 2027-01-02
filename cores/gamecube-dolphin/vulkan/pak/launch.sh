#!/bin/sh
# NextUI pak launcher for the optional PNGC Vulkan core.
# Copy this folder to Tools/h700/ or Emus/h700/ on the card.
# The GLES pak stays as it is. This script falls back to the GLES core.
set -eu
HERE=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
ROM=${1:-}
LOGDIR=${LOGS_PATH:-$HERE}
mkdir -p "$LOGDIR"
ROUTE=
if [ -f "$HERE/select-vulkan-route.sh" ]; then
	ROUTE=$HERE/select-vulkan-route.sh
elif [ -f "$HERE/../select-vulkan-route.sh" ]; then
	ROUTE=$HERE/../select-vulkan-route.sh
fi
if [ -n "$ROUTE" ]; then
	PNGC_ROUTE_DIR=$HERE
	export PNGC_ROUTE_DIR
	. "$ROUTE" >/dev/null
fi
if [ -f "$HERE/dolphin_vulkan_libretro.so" ]; then
	export PNGC_VULKAN_CORE=${PNGC_VULKAN_CORE:-$HERE/dolphin_vulkan_libretro.so}
fi
if [ -f "$HERE/dolphin_libretro.so" ]; then
	export PNGC_GLES_CORE=${PNGC_GLES_CORE:-$HERE/dolphin_libretro.so}
fi
LAUNCH=$HERE/launch-pngc-vulkan.sh
[ -f "$LAUNCH" ] || LAUNCH=$HERE/../launch-pngc-vulkan.sh
exec "$LAUNCH" "$ROM" > "$LOGDIR/PNGC-vulkan-launch.txt" 2>&1
