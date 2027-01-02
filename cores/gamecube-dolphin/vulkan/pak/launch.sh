#!/bin/sh
# NextUI pak launcher for the optional PNGC Vulkan core.
# Copy this folder to Emus/h700/NGCVK.pak. Do not replace Emus/h700/NGC.pak.
# The default GameCube entry keeps loading dolphin_libretro.so.
# This pak loads dolphin_vulkan_libretro.so and falls back to that GLES core.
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
# Leave the logged GLES core path alone. Only name the Vulkan file when it is
# beside this pak; otherwise the launcher looks next to dolphin_libretro.so.
if [ -f "$HERE/dolphin_vulkan_libretro.so" ]; then
	export PNGC_VULKAN_CORE=${PNGC_VULKAN_CORE:-$HERE/dolphin_vulkan_libretro.so}
fi
LAUNCH=$HERE/launch-pngc-vulkan.sh
[ -f "$LAUNCH" ] || LAUNCH=$HERE/../launch-pngc-vulkan.sh
exec "$LAUNCH" "$ROM" > "$LOGDIR/PNGC-vulkan-launch.txt" 2>&1
