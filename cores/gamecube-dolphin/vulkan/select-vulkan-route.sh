#!/bin/sh
# Choose the Vulkan driver for this process. POSIX sh.
# panfrost DRM -> PanVK, and set the G31 gate.
# mali_kbase -> malisx2.
# Source this file from launch.sh. It prints the route and exports driver env.
# PNGC_ROUTE_DIR can name the folder that holds panvk/ and malisx2/.

route=unknown
if [ -d /sys/module/panfrost ] || { [ -d /dev/dri ] && [ ! -e /dev/mali0 ] && [ ! -d /sys/module/mali_kbase ]; }; then
	route=panfrost-drm
elif [ -d /sys/module/mali_kbase ] || [ -e /dev/mali0 ]; then
	route=mali-kbase
fi

route_dir=${PNGC_ROUTE_DIR:-}
if [ -z "$route_dir" ]; then
	route_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
fi

case "$route" in
panfrost-drm)
	if [ -f "$route_dir/panvk/env.sh" ]; then
		. "$route_dir/panvk/env.sh"
	elif [ -f "$route_dir/../panvk/env.sh" ]; then
		. "$route_dir/../panvk/env.sh"
	elif [ -f /mnt/SDCARD/.userdata/shared/pngc-panvk/env.sh ]; then
		. /mnt/SDCARD/.userdata/shared/pngc-panvk/env.sh
	elif [ -f /mnt/sdcard/.userdata/shared/pngc-panvk/env.sh ]; then
		. /mnt/sdcard/.userdata/shared/pngc-panvk/env.sh
	else
		PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1
		DISABLE_WSI_LAYER=1
		export PAN_I_WANT_A_BROKEN_VULKAN_DRIVER DISABLE_WSI_LAYER
	fi
	;;
mali-kbase)
	if [ -f "$route_dir/malisx2/0.8.1/env.sh" ]; then
		. "$route_dir/malisx2/0.8.1/env.sh"
	elif [ -f "$route_dir/../malisx2/0.8.1/env.sh" ]; then
		. "$route_dir/../malisx2/0.8.1/env.sh"
	fi
	;;
esac

echo "$route"
