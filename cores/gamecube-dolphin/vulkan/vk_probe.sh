#!/bin/sh
# Stage A Vulkan probe for a BaseOS 2 / NextUI H700 card. POSIX sh / busybox.
# Primary route is panfrost DRM and Mesa PanVK. mali_kbase is only detected.
# Does not install anything and does not invent missing values.
# Usage: vk_probe.sh [REPORT]
set -eu

REPORT=${1:-pngc-vk-probe.txt}
: > "$REPORT"

say() {
	echo "$1" | tee -a "$REPORT"
}

have() {
	[ -e "$1" ]
}

read_or() {
	if [ -r "$1" ]; then
		tr -d '\r' < "$1" | head -n 1
	else
		echo unavailable
	fi
}

find_sd() {
	for d in "${SDCARD_PATH:-}" /mnt/sdcard /mnt/SDCARD /mnt/mmc /media/sdcard; do
		[ -n "$d" ] || continue
		if [ -d "$d/Emus" ] || [ -d "$d/.system" ] || [ -d "$d/Tools" ]; then
			echo "$d"
			return
		fi
	done
	if [ -d ./Emus ] || [ -d ./.system ]; then
		pwd
		return
	fi
	echo unavailable
}

say "pngc vk probe"
say "date=$(date 2>/dev/null || echo unavailable)"
say "uname=$(uname -a 2>/dev/null || echo unavailable)"
say "kernel=$(uname -r 2>/dev/null || echo unavailable)"
if have /sys/module/panfrost; then say "panfrost_module=present"; else say "panfrost_module=absent"; fi
if have /sys/module/mali_kbase; then say "mali_kbase_module=present"; else say "mali_kbase_module=absent"; fi
say "kbase_version=$(read_or /sys/module/mali_kbase/version)"
if have /dev/mali0; then say "dev_mali0=present"; else say "dev_mali0=absent"; fi
if have /dev/dri; then say "dev_dri=present"; else say "dev_dri=absent"; fi
if have /dev/dri/card0; then say "dev_dri_card0=present"; else say "dev_dri_card0=absent"; fi

render=absent
for n in /dev/dri/renderD*; do
	if [ -e "$n" ]; then
		say "render_node=$n"
		render=present
	fi
done
say "renderD=$render"
if have /dev/fb0; then say "dev_fb0=present"; else say "dev_fb0=absent"; fi

route=unknown
if have /sys/module/panfrost || { [ "$render" = present ] && ! have /dev/mali0 && [ ! -d /sys/module/mali_kbase ]; }; then
	route=panfrost-drm
elif have /sys/module/mali_kbase || have /dev/mali0; then
	route=mali-kbase
fi
say "route=$route"
if [ "$route" = panfrost-drm ]; then
	say "primary_driver=Mesa PanVK on panfrost DRM"
	say "panvk_gate=Mali-G31 is Bifrost v7; Mesa 26.2.5 hides PanVK unless PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1"
	say "panvk_api_from_source=Mesa 26.2.5 reports Vulkan 1.0 for PAN_ARCH < 10"
	say "fallback_driver=mali_kbase is only recorded; it is not the BaseOS 2 route"
elif [ "$route" = mali-kbase ]; then
	say "primary_driver=not panfrost"
	say "fallback_driver=mali_kbase detected; malisx2 is the secondary path"
else
	say "primary_driver=unknown until panfrost or a render node is visible"
fi

if have /sys/module/panfrost/version; then
	say "panfrost_version=$(read_or /sys/module/panfrost/version)"
else
	say "panfrost_version=unavailable"
fi

mesa=unavailable
for f in /usr/lib/aarch64-linux-gnu/libgallium-*.so /usr/lib/libgallium-*.so \
	/usr/lib/baseos-mainline/libgallium-*.so; do
	if [ -e "$f" ]; then
		say "mesa_lib=$f"
		mesa=$(basename "$f")
		if command -v strings >/dev/null 2>&1; then
			ver=$(strings "$f" 2>/dev/null | grep -m1 'Mesa ' || true)
			[ -n "$ver" ] && say "mesa_string=$ver"
		fi
	fi
done
if [ "$mesa" = unavailable ]; then
	for f in /usr/lib/aarch64-linux-gnu/libEGL.so.1 /usr/lib/libEGL.so.1 \
		/usr/lib/aarch64-linux-gnu/libGLESv2.so.2 /usr/lib/libGLESv2.so.2; do
		if [ -e "$f" ] && command -v strings >/dev/null 2>&1; then
			ver=$(strings "$f" 2>/dev/null | grep -m1 'Mesa ' || true)
			if [ -n "$ver" ]; then
				mesa=$ver
				break
			fi
		fi
	done
fi
say "mesa=$mesa"

glibc=unavailable
if command -v ldd >/dev/null 2>&1; then
	glibc=$(ldd --version 2>/dev/null | head -n 1 || echo unavailable)
elif [ -x /lib/aarch64-linux-gnu/libc.so.6 ]; then
	glibc=$(/lib/aarch64-linux-gnu/libc.so.6 2>/dev/null | head -n 1 || echo unavailable)
elif [ -x /lib/libc.so.6 ]; then
	glibc=$(/lib/libc.so.6 2>/dev/null | head -n 1 || echo unavailable)
elif [ -x /usr/lib/aarch64-linux-gnu/libc.so.6 ]; then
	glibc=$(/usr/lib/aarch64-linux-gnu/libc.so.6 2>/dev/null | head -n 1 || echo unavailable)
fi
say "glibc=$glibc"
say "glibc_note=Device log 2027-01-01 starts minarch with .userdata/shared/runtime/glibc-2.39. The line above is the libc of this probe process."
for d in /mnt/SDCARD/.userdata/shared/runtime/glibc-2.39 /mnt/sdcard/.userdata/shared/runtime/glibc-2.39; do
	if [ -x "$d/ld-linux-aarch64.so.1" ]; then
		say "glibc_runtime=$d"
		if [ -x "$d/libc.so.6" ]; then
			say "glibc_runtime_id=$("$d/libc.so.6" 2>/dev/null | head -n 1 || echo unavailable)"
		fi
	fi
done
if [ -f /mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so ]; then
	say "gles_core=/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so"
elif [ -f /mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_libretro.so ]; then
	say "gles_core=/mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_libretro.so"
else
	say "gles_core=absent"
fi
say "gles_core_name=dolphin_libretro.so is the PNGC H700 core; this probe does not rename it"
if [ -f /mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so ]; then
	say "vulkan_core=/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so"
elif [ -f /mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so ]; then
	say "vulkan_core=/mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so"
else
	say "vulkan_core=absent"
fi
if [ -d /mnt/SDCARD/.userdata/shared/pngc-panvk ] || [ -d /mnt/sdcard/.userdata/shared/pngc-panvk ]; then
	say "panvk_prefix=present"
else
	say "panvk_prefix=absent"
fi

say "graphics_libs:"
for p in /usr/lib/libmali.so /usr/lib/aarch64-linux-gnu/libmali.so \
	/usr/lib/libEGL.so.1 /usr/lib/aarch64-linux-gnu/libEGL.so.1 \
	/usr/lib/libGLESv2.so.2 /usr/lib/aarch64-linux-gnu/libGLESv2.so.2 \
	/usr/lib/libgbm.so.1 /usr/lib/aarch64-linux-gnu/libgbm.so.1 \
	/usr/lib/libdrm.so.2 /usr/lib/aarch64-linux-gnu/libdrm.so.2 \
	/usr/lib/baseos2/libSDL2-2.0.so.0; do
	if have "$p"; then say "  $p"; fi
done

say "vulkan_libs:"
found_vk=0
for p in /usr/lib/libvulkan.so.1 /usr/lib/aarch64-linux-gnu/libvulkan.so.1 \
	/usr/lib/libvulkan_panfrost.so /usr/lib/aarch64-linux-gnu/libvulkan_panfrost.so \
	/mnt/SDCARD/.userdata/shared/pngc-panvk/lib/libvulkan.so.1 \
	/mnt/sdcard/.userdata/shared/pngc-panvk/lib/libvulkan.so.1 \
	/mnt/SDCARD/.userdata/shared/pngc-panvk/lib/libvulkan_panfrost.so \
	/mnt/sdcard/.userdata/shared/pngc-panvk/lib/libvulkan_panfrost.so; do
	if have "$p"; then
		say "  $p"
		found_vk=1
	fi
done
[ "$found_vk" = 1 ] || say "  none found in the usual system paths"

say "icd:"
for d in /usr/share/vulkan/icd.d /etc/vulkan/icd.d \
	/mnt/SDCARD/.userdata/shared/pngc-panvk/share/vulkan/icd.d \
	/mnt/sdcard/.userdata/shared/pngc-panvk/share/vulkan/icd.d; do
	if [ -d "$d" ]; then
		for f in "$d"/*.json; do
			[ -f "$f" ] || continue
			say "  $f"
		done
	fi
done
say "VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-unset}"
say "VK_DRIVER_FILES=${VK_DRIVER_FILES:-unset}"
say "PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=${PAN_I_WANT_A_BROKEN_VULKAN_DRIVER:-unset}"
say "DISABLE_WSI_LAYER=${DISABLE_WSI_LAYER:-unset}"
say "SDL_VIDEODRIVER=${SDL_VIDEODRIVER:-unset}"

SD=$(find_sd)
say "sd_root=$SD"
frontend=unknown
if [ -n "${SDCARD_PATH:-}" ] || [ -d /.system ] || { [ "$SD" != unavailable ] && [ -d "$SD/.system" ]; }; then
	frontend=nextui
fi
if command -v minarch.elf >/dev/null 2>&1; then
	frontend=nextui
	say "minarch=$(command -v minarch.elf)"
elif [ "$SD" != unavailable ] && [ -x "$SD/.system/h700/bin/minarch.elf" ]; then
	frontend=nextui
	say "minarch=$SD/.system/h700/bin/minarch.elf"
else
	say "minarch=unavailable"
fi
if [ -x /usr/bin/baseos ]; then
	say "baseos_command=present"
	frontend=nextui-or-baseos2
fi
if [ -f /etc/baseos-release ] || [ -f /run/baseos/release ] || [ -f /etc/os-release ]; then
	say "os_release=$(read_or /etc/os-release)"
fi
if command -v retroarch >/dev/null 2>&1; then
	say "retroarch=$(command -v retroarch)"
else
	say "retroarch=unavailable"
fi
say "frontend_guess=$frontend"
say "display_note=Device log maps minarch to libEGL, libgbm, dri_gbm.so, libgallium-26.2.5.so and SDL2. DRM framebuffers are XR24 640x480. Panfrost is the GPU; sun4i-drm is the display engine."
say "note=This report is a probe. It is not a game benchmark and not a claim that Vulkan works."
say "wrote $REPORT"
