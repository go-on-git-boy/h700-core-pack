#!/bin/sh
# Isolated malisx2 install for a NextUI-style card. POSIX sh / busybox.
# Does not replace the kernel, libmali, EGL, or any system graphics library.
#
# Usage:
#   install_malisx2.sh --tarball FILE [--sha256 HEX] [--root DIR]
#   install_malisx2.sh --uninstall [--root DIR]
#
# Default root on a NextUI card:
#   $SDCARD_PATH/Tools/h700/PNGC Vulkan.pak/malisx2
# Fallback:
#   /opt/malisx2
set -eu

VER=0.8.1
EXPECT=0348b7dfcd88fb6454b62d832864a79ba7ab64c8aae601038220a567d106f514
LIB_EXPECT=910481a961bbb50bfac5996ceeb0bfe95d930097383b23728f00f7709e13dd3e
TARBALL=
ROOT=
UNINSTALL=0

while [ $# -gt 0 ]; do
	case "$1" in
	--tarball) TARBALL=$2; shift 2 ;;
	--sha256) EXPECT=$2; shift 2 ;;
	--root) ROOT=$2; shift 2 ;;
	--uninstall) UNINSTALL=1; shift ;;
	-h|--help)
		sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
		exit 0
		;;
	*) echo "unknown argument: $1" >&2; exit 2 ;;
	esac
done

find_sd() {
	for d in "${SDCARD_PATH:-}" /mnt/sdcard /mnt/SDCARD; do
		[ -n "$d" ] || continue
		if [ -d "$d/Emus" ] || [ -d "$d/.system" ] || [ -d "$d/Tools" ]; then
			echo "$d"
			return
		fi
	done
	echo ""
}

if [ -z "$ROOT" ]; then
	SD=$(find_sd)
	if [ -n "$SD" ]; then
		ROOT="$SD/Tools/h700/PNGC Vulkan.pak/malisx2"
	else
		ROOT=/opt/malisx2
	fi
fi

DEST="$ROOT/$VER"

if [ "$UNINSTALL" = 1 ]; then
	if [ -d "$DEST" ]; then
		rm -rf "$DEST"
		echo "removed $DEST"
	else
		echo "nothing to remove at $DEST"
	fi
	# Leave the pak folder if other files remain. Never touch system libs.
	exit 0
fi

if [ -d /sys/module/panfrost ] && [ ! -d /sys/module/mali_kbase ] && [ ! -e /dev/mali0 ]; then
	echo "this image looks like panfrost DRM, not mali_kbase. malisx2 is the kbase fallback." >&2
	echo "use install_panvk.sh for the panfrost route." >&2
	exit 1
fi

if [ -z "$TARBALL" ] || [ ! -f "$TARBALL" ]; then
	echo "need --tarball pointing at malisx2-${VER}-aarch64.tar.gz" >&2
	exit 2
fi

if command -v sha256sum >/dev/null 2>&1; then
	GOT=$(sha256sum "$TARBALL" | awk '{print $1}')
elif command -v shasum >/dev/null 2>&1; then
	GOT=$(shasum -a 256 "$TARBALL" | awk '{print $1}')
else
	echo "no sha256 tool" >&2
	exit 1
fi
if [ "$GOT" != "$EXPECT" ]; then
	echo "checksum mismatch: got $GOT expected $EXPECT" >&2
	exit 1
fi

glibc_line=unavailable
if command -v ldd >/dev/null 2>&1; then
	glibc_line=$(ldd --version 2>/dev/null | head -n 1 || echo unavailable)
fi
echo "glibc: $glibc_line"
echo "malisx2 0.8.1 needs glibc 2.34 or newer, plus libdrm and libgbm."
echo "This image's glibc is whatever the line above says. If it is unknown or older, do not install."

TMP=$(mktemp -d 2>/dev/null || echo "/tmp/malisx2-unpack-$$")
mkdir -p "$TMP"
tar -xzf "$TARBALL" -C "$TMP"
SRC="$TMP/malisx2/$VER"
if [ ! -f "$SRC/libvulkan_malisx2.so" ]; then
	echo "tarball does not contain malisx2/$VER/libvulkan_malisx2.so" >&2
	rm -rf "$TMP"
	exit 1
fi
if command -v sha256sum >/dev/null 2>&1; then
	LIBGOT=$(sha256sum "$SRC/libvulkan_malisx2.so" | awk '{print $1}')
	if [ "$LIBGOT" != "$LIB_EXPECT" ]; then
		echo "driver checksum mismatch: $LIBGOT" >&2
		rm -rf "$TMP"
		exit 1
	fi
fi

mkdir -p "$DEST"
cp "$SRC/libvulkan_malisx2.so" "$DEST/libvulkan_malisx2.so"
# Absolute library path so the loader does not depend on the process cwd.
cat > "$DEST/malisx2_icd.aarch64.json" <<EOF
{
    "file_format_version": "1.0.0",
    "ICD": {
        "library_path": "$DEST/libvulkan_malisx2.so",
        "api_version": "1.3.0"
    }
}
EOF
cat > "$DEST/env.sh" <<EOF
# Source from a launch.sh. Affects only this process tree.
VK_DRIVER_FILES="$DEST/malisx2_icd.aarch64.json"
VK_ICD_FILENAMES="$DEST/malisx2_icd.aarch64.json"
export VK_DRIVER_FILES VK_ICD_FILENAMES
EOF
chmod 644 "$DEST/libvulkan_malisx2.so" "$DEST/malisx2_icd.aarch64.json" "$DEST/env.sh"
rm -rf "$TMP"
echo "installed $DEST"
echo "system graphics libraries were not modified"
echo "rollback: $0 --uninstall --root $ROOT"
