#!/bin/sh
# Secondary path: RetroArch Vulkan launch, with rollback of the config snippet.
# NextUI minarch is the primary frontend. Use this only if RetroArch is present
# and was built with the Vulkan video driver.
#
#   pngc_vulkan_ra.sh enable CONFIG CORE ROM
#   pngc_vulkan_ra.sh rollback CONFIG
set -eu

CMD=${1:-}
CFG=${2:-}
CORE=${3:-}
ROM=${4:-}

if [ "$CMD" = rollback ]; then
	if [ -z "$CFG" ]; then
		echo "usage: pngc_vulkan_ra.sh rollback CONFIG" >&2
		exit 2
	fi
	if [ -f "$CFG.pngc-vulkan.bak" ]; then
		mv "$CFG.pngc-vulkan.bak" "$CFG"
		echo "restored $CFG"
	else
		echo "no backup at $CFG.pngc-vulkan.bak"
	fi
	rm -f "$CFG.pngc-vulkan"
	exit 0
fi

if [ "$CMD" != enable ] || [ -z "$CFG" ] || [ -z "$CORE" ] || [ -z "$ROM" ]; then
	echo "usage: pngc_vulkan_ra.sh enable CONFIG CORE ROM" >&2
	exit 2
fi

if ! command -v retroarch >/dev/null 2>&1; then
	echo "retroarch not found" >&2
	exit 1
fi
if ! retroarch --features 2>/dev/null | grep -qi vulkan; then
	if ! strings "$(command -v retroarch)" 2>/dev/null | grep -q video_vulkan; then
		echo "this RetroArch does not appear to include the Vulkan video driver" >&2
		exit 1
	fi
fi

if [ -f "$CFG" ] && [ ! -f "$CFG.pngc-vulkan.bak" ]; then
	cp "$CFG" "$CFG.pngc-vulkan.bak"
fi
cat > "$CFG.pngc-vulkan" <<EOF
video_driver = "vulkan"
EOF
exec retroarch -c "$CFG" --appendconfig "$CFG.pngc-vulkan" -L "$CORE" "$ROM"
