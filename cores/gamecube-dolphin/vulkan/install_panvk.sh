#!/bin/sh
# Isolated PanVK install for the 2027-01-01 H700 image. POSIX sh / busybox.
# Does not replace the kernel, Mesa GLES, EGL, GBM, or the glibc 2.39 runtime.
# The device log ships Mesa 26.2.5 Gallium and no Vulkan loader, so this script
# does not download a driver. Pass a prefix from build-panvk.sh.
#
# Card layout, matching the staged prefix:
#   .userdata/shared/pngc-panvk/lib/libvulkan_panfrost.so
#   .userdata/shared/pngc-panvk/lib/libvulkan.so.1
#   .userdata/shared/pngc-panvk/share/vulkan/icd.d/panfrost_icd.aarch64.json
#   .userdata/shared/pngc-panvk/env.sh
#
# Usage:
#   install_panvk.sh --from DIR [--root DIR]
#   install_panvk.sh --driver FILE --sha256 HEX [--loader FILE] [--root DIR]
#   install_panvk.sh --uninstall [--root DIR]
set -eu

FROM=
DRIVER=
EXPECT=
LOADER=
ROOT=
UNINSTALL=0

while [ $# -gt 0 ]; do
	case "$1" in
	--from) FROM=$2; shift 2 ;;
	--driver) DRIVER=$2; shift 2 ;;
	--sha256) EXPECT=$2; shift 2 ;;
	--loader) LOADER=$2; shift 2 ;;
	--root) ROOT=$2; shift 2 ;;
	--uninstall) UNINSTALL=1; shift ;;
	-h|--help)
		sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
		exit 0
		;;
	*) echo "unknown argument: $1" >&2; exit 2 ;;
	esac
done

find_sd() {
	for d in "${SDCARD_PATH:-}" /mnt/sdcard /mnt/SDCARD; do
		[ -n "$d" ] || continue
		if [ -d "$d/Emus" ] || [ -d "$d/.system" ] || [ -d "$d/Tools" ] || [ -d "$d/.userdata" ]; then
			echo "$d"
			return
		fi
	done
	echo ""
}

if [ -z "$ROOT" ]; then
	SD=$(find_sd)
	if [ -n "$SD" ]; then
		ROOT="$SD/.userdata/shared/pngc-panvk"
	else
		ROOT=/opt/pngc-panvk
	fi
fi

if [ "$UNINSTALL" = 1 ]; then
	if [ -d "$ROOT" ]; then
		rm -rf "$ROOT"
		echo "removed $ROOT"
	else
		echo "nothing to remove at $ROOT"
	fi
	echo "system Mesa was not modified"
	exit 0
fi

# The default card path requires panfrost DRM. An explicit --root may stage a
# card tree on a build machine that has no GPU.
if [ ! -d /sys/module/panfrost ] && [ ! -e /dev/dri/renderD128 ] && [ ! -d /dev/dri ]; then
	case "$ROOT" in
	*/.userdata/shared/pngc-panvk|/opt/pngc-panvk)
		echo "panfrost DRM was not detected. mali_kbase is only a secondary fallback." >&2
		exit 1
		;;
	esac
fi

if [ -n "$FROM" ]; then
	if [ ! -f "$FROM/lib/libvulkan_panfrost.so" ]; then
		echo "missing $FROM/lib/libvulkan_panfrost.so" >&2
		exit 2
	fi
	DRIVER=$FROM/lib/libvulkan_panfrost.so
	if [ -z "$EXPECT" ]; then
		if command -v sha256sum >/dev/null 2>&1; then
			EXPECT=$(sha256sum "$DRIVER" | awk '{print $1}')
		fi
	fi
	if [ -f "$FROM/lib/libvulkan.so.1" ]; then
		LOADER=$FROM/lib/libvulkan.so.1
	fi
fi

if [ -z "$DRIVER" ] || [ ! -f "$DRIVER" ] || [ -z "$EXPECT" ]; then
	echo "need --from DIR, or --driver libvulkan_panfrost.so and --sha256" >&2
	echo "Build the prefix with vulkan/build-panvk.sh. This image does not ship PanVK." >&2
	exit 2
fi

if command -v sha256sum >/dev/null 2>&1; then
	GOT=$(sha256sum "$DRIVER" | awk '{print $1}')
else
	echo "no sha256 tool" >&2
	exit 1
fi
if [ "$GOT" != "$EXPECT" ]; then
	echo "checksum mismatch: got $GOT expected $EXPECT" >&2
	exit 1
fi

mkdir -p "$ROOT/lib" "$ROOT/share/vulkan/icd.d"
cp "$DRIVER" "$ROOT/lib/libvulkan_panfrost.so"
if [ -n "$LOADER" ]; then
	cp "$LOADER" "$ROOT/lib/libvulkan.so.1"
fi
if [ -n "$FROM" ] && [ -f "$FROM/BUILD.txt" ]; then
	cp "$FROM/BUILD.txt" "$ROOT/BUILD.txt"
fi
# Relative to the ICD file, so the prefix can be copied as a tree.
cat > "$ROOT/share/vulkan/icd.d/panfrost_icd.aarch64.json" <<'EOF'
{
    "file_format_version": "1.0.1",
    "ICD": {
        "library_path": "../../../lib/libvulkan_panfrost.so",
        "library_arch": "64",
        "api_version": "1.4.354"
    }
}
EOF
cat > "$ROOT/env.sh" <<'EOF'
# Source from a launch.sh. Affects only this process tree.
# Does not replace system Mesa, EGL, GLES, GBM, or the glibc 2.39 runtime.
# Mali-G31 is Bifrost v7. Mesa 26.2.5 PanVK stays hidden without this flag.
PANVK_ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1
DISABLE_WSI_LAYER=1
VK_DRIVER_FILES="$PANVK_ROOT/share/vulkan/icd.d/panfrost_icd.aarch64.json"
VK_ICD_FILENAMES="$PANVK_ROOT/share/vulkan/icd.d/panfrost_icd.aarch64.json"
GLIBC_RT=
for d in /mnt/SDCARD/.userdata/shared/runtime/glibc-2.39 /mnt/sdcard/.userdata/shared/runtime/glibc-2.39; do
	[ -d "$d" ] && GLIBC_RT=$d && break
done
# glibc 2.39 stays first. The isolated loader sits ahead of the system libs.
if [ -n "$GLIBC_RT" ]; then
	LD_LIBRARY_PATH="$GLIBC_RT:$PANVK_ROOT/lib:/mnt/SDCARD/.system/h700/lib:/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
else
	LD_LIBRARY_PATH="$PANVK_ROOT/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
export PAN_I_WANT_A_BROKEN_VULKAN_DRIVER DISABLE_WSI_LAYER VK_DRIVER_FILES VK_ICD_FILENAMES LD_LIBRARY_PATH
EOF
echo "installed $ROOT"
echo "icd $ROOT/share/vulkan/icd.d/panfrost_icd.aarch64.json"
echo "system graphics libraries were not modified"
echo "rollback: $0 --uninstall --root $ROOT"
