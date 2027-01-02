#!/bin/sh
# Install the optional Vulkan core beside the default GLES core.
# Does not rename, replace, or delete dolphin_libretro.so.
# Does not edit Emus/h700/NGC.pak.
#
# Usage:
#   install-core.sh --core dolphin_vulkan_libretro.so [--sd DIR]
#   install-core.sh --uninstall [--sd DIR]
set -eu

CORE=
SD=
UNINSTALL=0

while [ $# -gt 0 ]; do
	case "$1" in
	--core) CORE=$2; shift 2 ;;
	--sd) SD=$2; shift 2 ;;
	--uninstall) UNINSTALL=1; shift ;;
	-h|--help)
		sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
		exit 0
		;;
	*) echo "unknown argument: $1" >&2; exit 2 ;;
	esac
done

if [ -z "$SD" ]; then
	for d in "${SDCARD_PATH:-}" /mnt/sdcard /mnt/SDCARD; do
		[ -n "$d" ] || continue
		if [ -d "$d/Emus" ] || [ -d "$d/Roms" ] || [ -d "$d/.userdata" ]; then
			SD=$d
			break
		fi
	done
fi
if [ -z "$SD" ]; then
	echo "set --sd to the card root" >&2
	exit 2
fi

COREDIR="$SD/Roms/.card2/.emulators/cores"
GLES="$COREDIR/dolphin_libretro.so"
VK="$COREDIR/dolphin_vulkan_libretro.so"
PAK="$SD/Emus/h700/NGCVK.pak"
HERE=$(CDPATH= cd -- "$(dirname "$0")" && pwd)

if [ "$UNINSTALL" = 1 ]; then
	rm -f "$VK"
	rm -rf "$PAK"
	echo "removed $VK"
	echo "removed $PAK"
	echo "left $GLES and Emus/h700/NGC.pak unchanged"
	exit 0
fi

if [ -z "$CORE" ] || [ ! -f "$CORE" ]; then
	echo "need --core dolphin_vulkan_libretro.so" >&2
	exit 2
fi
case "$(basename "$CORE")" in
dolphin_libretro.so)
	echo "refusing to install the GLES filename as the Vulkan core" >&2
	exit 2
	;;
esac

mkdir -p "$COREDIR" "$PAK"
# Copy beside the GLES core. Never write dolphin_libretro.so.
cp "$CORE" "$VK"
cp "$HERE/pak/launch.sh" "$PAK/launch.sh"
cp "$HERE/pak/default.cfg" "$PAK/default.cfg"
cp "$HERE/launch-pngc-vulkan.sh" "$PAK/launch-pngc-vulkan.sh"
cp "$HERE/select-vulkan-route.sh" "$PAK/select-vulkan-route.sh"
chmod 755 "$PAK/launch.sh" "$PAK/launch-pngc-vulkan.sh" "$PAK/select-vulkan-route.sh"
echo "installed $VK"
echo "installed $PAK"
if [ -f "$GLES" ]; then
	echo "left $GLES unchanged"
else
	echo "GLES core $GLES was not present; this script did not create it"
fi
echo "NGC.pak was not modified"
echo "rollback: $0 --uninstall --sd $SD"
