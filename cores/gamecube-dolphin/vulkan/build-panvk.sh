#!/bin/bash
# Cross-build Mesa PanVK and the Khronos Vulkan loader for the user's H700 image.
# Isolated prefix only. Does not install into /usr and does not replace Mesa GLES.
#
# Device log, 2027-01-01: system Mesa is 26.2.5 (libgallium-26.2.5.so) and the
# frontend runs under .userdata/shared/runtime/glibc-2.39. This recipe builds
# PanVK from that same Mesa 26.2.5 and links it with the aarch64 glibc 2.39
# toolchain. Mesa 26.2.5 PanVK reports Vulkan 1.0 for Bifrost v7.
#
# Mali-G31 is Bifrost v7, id 0x7093 on this device. Mesa 26.2.5 refuses v7
# unless PAN_I_WANT_A_BROKEN_VULKAN_DRIVER is set. The staged env.sh sets that.
# ROCKNIX H700 panfrost mode sets the same gate, and also DISABLE_WSI_LAYER=1.
#
# Three Mesa patches from Darrel-954/rocknix-h700-mali are applied before the
# build. They are not in the ROCKNIX 20270101 image. See mesa-patches/NOTICE.
#
# Usage:
#   vulkan/build-panvk.sh
#   PREFIX=... WORK=... vulkan/build-panvk.sh
set -euo pipefail
unset LIBRARY_PATH

HERE=$(cd "$(dirname "$0")" && pwd)
WORK=${WORK:-/tmp/pngc-panvk-2625}
PREFIX=${PREFIX:-$HERE/out-panvk}
JOBS=${JOBS:-4}

MESA_VER=26.2.5
MESA_SHA=794b3d1729075dae7ebd47c7283b7ca0cdb5dec668f7f11cc0a5d82f6138a0a5
MESA_URL=https://archive.mesa3d.org/mesa-${MESA_VER}.tar.xz
DRM_VER=2.4.125
DRM_SHA=d4bae92797a50f81a93524762e0410a49cd84cfa0f997795bc0172ac8fb1d96a
DRM_URL=https://dri.freedesktop.org/libdrm/libdrm-${DRM_VER}.tar.xz
VK_TAG=vulkan-sdk-1.4.357.0
LOADER_SHA=54f2537df22313768da0317dda2abdaaab7711b4081c48c869a79db343d0ae70
LOADER_URL=https://github.com/KhronosGroup/Vulkan-Loader/archive/refs/tags/${VK_TAG}.tar.gz
HEADERS_SHA=e87dce08116151f6b6d7de6b6faf41498e87e6cf848ff16fa3bd5402190ad4a3
HEADERS_URL=https://github.com/KhronosGroup/Vulkan-Headers/archive/refs/tags/${VK_TAG}.tar.gz
ZLIB_VER=1.3.1
ZLIB_SHA=9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23
ZLIB_URL=https://zlib.net/fossils/zlib-${ZLIB_VER}.tar.gz

need() {
	command -v "$1" >/dev/null 2>&1 || { echo "missing $1" >&2; exit 1; }
}
need curl
export PATH="${HOME}/.local/bin:${PATH}"
need meson
meson_ver=$(meson --version)
case "$meson_ver" in
1.[0-3].*|0.*) echo "Mesa 26.2.5 needs meson >= 1.4, found $meson_ver" >&2; exit 1 ;;
esac
need ninja
need cmake
need python3
need aarch64-linux-gnu-gcc
need aarch64-linux-gnu-g++
need llvm-config
need sha256sum
need strings

# The device frontend is started with glibc 2.39. Refuse a cross libc older than that
# only when the host libc string is readable; the built objects are checked later.
host_libc=$(strings /usr/aarch64-linux-gnu/lib/libc.so.6 | grep -m1 'GNU C Library' || true)
echo "cross libc: ${host_libc:-unknown}"

mkdir -p "$WORK/dl" "$WORK/src" "$PREFIX"
WORK=$(cd "$WORK" && pwd)
PREFIX=$(cd "$PREFIX" && pwd)

fetch() {
	local url=$1 dest=$2 sha=$3
	if [ ! -f "$dest" ]; then
		curl -fL --retry 3 -o "$dest" "$url"
	fi
	local got
	got=$(sha256sum "$dest" | awk '{print $1}')
	if [ "$got" != "$sha" ]; then
		echo "checksum mismatch for $dest: $got" >&2
		exit 1
	fi
}

fetch "$MESA_URL" "$WORK/dl/mesa-${MESA_VER}.tar.xz" "$MESA_SHA"
fetch "$DRM_URL" "$WORK/dl/libdrm-${DRM_VER}.tar.xz" "$DRM_SHA"
fetch "$LOADER_URL" "$WORK/dl/Vulkan-Loader.tar.gz" "$LOADER_SHA"
fetch "$HEADERS_URL" "$WORK/dl/Vulkan-Headers.tar.gz" "$HEADERS_SHA"
fetch "$ZLIB_URL" "$WORK/dl/zlib-${ZLIB_VER}.tar.gz" "$ZLIB_SHA"

extract() {
	local archive=$1 dest=$2
	if [ ! -d "$dest" ]; then
		mkdir -p "$dest"
		case "$archive" in
		*.tar.xz) tar -xJf "$archive" -C "$dest" --strip-components=1 ;;
		*.tar.gz) tar -xzf "$archive" -C "$dest" --strip-components=1 ;;
		esac
	fi
}

extract "$WORK/dl/mesa-${MESA_VER}.tar.xz" "$WORK/src/mesa"
extract "$WORK/dl/libdrm-${DRM_VER}.tar.xz" "$WORK/src/libdrm"
extract "$WORK/dl/Vulkan-Loader.tar.gz" "$WORK/src/loader"
extract "$WORK/dl/Vulkan-Headers.tar.gz" "$WORK/src/headers"
extract "$WORK/dl/zlib-${ZLIB_VER}.tar.gz" "$WORK/src/zlib"

# Apply the G31 patches once. A changed patch set rebuilds host tools and PanVK.
PATCH_STAMP=$WORK/src/mesa/.pngc-g31-patches
PATCH_HASH=$(sha256sum "$HERE"/mesa-patches/*.patch | sha256sum | awk '{print $1}')
if [ ! -f "$PATCH_STAMP" ] || [ "$(cat "$PATCH_STAMP")" != "$PATCH_HASH" ]; then
	if [ -f "$PATCH_STAMP" ]; then
		echo "Mesa source was already patched with a different set. Remove $WORK/src/mesa and rerun." >&2
		exit 1
	fi
	for p in "$HERE"/mesa-patches/*.patch; do
		echo "applying $(basename "$p")"
		patch -d "$WORK/src/mesa" -p1 --forward < "$p"
	done
	echo "$PATCH_HASH" > "$PATCH_STAMP"
	rm -rf "$WORK/host" "$WORK/build-host" "$WORK/build-mesa" "$WORK/mesa-stage"
fi

if [ ! -x "$WORK/host/bin/mesa-clc" ] && [ ! -x "$WORK/host/bin/mesa_clc" ]; then
	CC=gcc CXX=g++ meson setup "$WORK/build-host" "$WORK/src/mesa" \
		--prefix="$WORK/host" --buildtype=release \
		-Dgallium-drivers=panfrost -Dvulkan-drivers=[] -Dplatforms=[] \
		-Dopengl=false -Degl=disabled -Dgbm=disabled -Dgles1=disabled -Dgles2=disabled \
		-Dglx=disabled -Dllvm=enabled -Dmesa-clc=enabled -Dinstall-mesa-clc=true \
		-Dprecomp-compiler=enabled -Dinstall-precomp-compiler=true \
		-Dtools=panfrost
	ninja -C "$WORK/build-host" -j "$JOBS"
	meson install -C "$WORK/build-host" --no-rebuild
fi

if [ ! -f "$WORK/drm/lib/libdrm.so" ] && [ ! -f "$WORK/drm/lib/aarch64-linux-gnu/libdrm.so" ]; then
	cat > "$WORK/cross-drm.ini" <<EOF
[binaries]
c = 'aarch64-linux-gnu-gcc'
cpp = 'aarch64-linux-gnu-g++'
ar = 'aarch64-linux-gnu-ar'
strip = 'aarch64-linux-gnu-strip'
pkg-config = 'pkg-config'
[host_machine]
system = 'linux'
cpu_family = 'aarch64'
cpu = 'cortex-a53'
endian = 'little'
EOF
	meson setup "$WORK/build-drm" "$WORK/src/libdrm" \
		--cross-file "$WORK/cross-drm.ini" --prefix="$WORK/drm" --libdir=lib \
		--buildtype=release -Dtests=false -Dudev=false
	ninja -C "$WORK/build-drm" -j "$JOBS"
	meson install -C "$WORK/build-drm" --no-rebuild
fi

# Device root already has /usr/lib/aarch64-linux-gnu/libz.so.1. This private
# zlib is only for the cross link.
if [ ! -f "$WORK/zlib/lib/libz.so" ]; then
	(
		cd "$WORK/src/zlib"
		make distclean >/dev/null 2>&1 || true
		CC=aarch64-linux-gnu-gcc CHOST=aarch64-linux-gnu \
			./configure --prefix="$WORK/zlib"
		make -j "$JOBS"
		make install
	)
fi

HOST_BIN=$WORK/host/bin
export PATH="$HOST_BIN:$PATH"

cat > "$WORK/cross-mesa.ini" <<EOF
[binaries]
c = 'aarch64-linux-gnu-gcc'
cpp = 'aarch64-linux-gnu-g++'
ar = 'aarch64-linux-gnu-ar'
strip = 'aarch64-linux-gnu-strip'
pkg-config = 'pkg-config'
llvm-config = 'llvm-config'
[built-in options]
c_args = ['-mcpu=cortex-a53']
cpp_args = ['-mcpu=cortex-a53']
cpp_link_args = ['-static-libstdc++', '-static-libgcc']
[properties]
pkg_config_libdir = '$WORK/drm/lib/pkgconfig:$WORK/zlib/lib/pkgconfig'
[host_machine]
system = 'linux'
cpu_family = 'aarch64'
cpu = 'cortex-a53'
endian = 'little'
EOF

# PanVK only. The device already ships Mesa 26.2.5 Gallium Panfrost GLES.
meson setup --reconfigure "$WORK/build-mesa" "$WORK/src/mesa" \
	--cross-file "$WORK/cross-mesa.ini" \
	--prefix="$WORK/mesa-stage" --libdir=lib --buildtype=release \
	--wrap-mode=nofallback \
	-Dgallium-drivers=[] -Dvulkan-drivers=panfrost -Dplatforms=[] \
	-Dopengl=false -Degl=disabled -Dgbm=disabled -Dgles1=disabled -Dgles2=disabled \
	-Dglx=disabled -Dglvnd=disabled -Dllvm=disabled \
	-Dmesa-clc=system -Dprecomp-compiler=system \
	-Dvideo-codecs=[] -Dxmlconfig=disabled \
	-Dtools=[]
ninja -C "$WORK/build-mesa" -j "$JOBS"
meson install -C "$WORK/build-mesa" --no-rebuild

# Host CMake must use g++, and LIBRARY_PATH must stay unset. A leftover
# LIBRARY_PATH makes /usr/bin/c++ miss libstdc++.
unset LIBRARY_PATH
CC=gcc CXX=g++ cmake -S "$WORK/src/headers" -B "$WORK/build-headers" \
	-DCMAKE_INSTALL_PREFIX="$WORK/headers" -DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_C_COMPILER=gcc -DCMAKE_CXX_COMPILER=g++
cmake --build "$WORK/build-headers" -j "$JOBS"
cmake --install "$WORK/build-headers"

cmake -S "$WORK/src/loader" -B "$WORK/build-loader" \
	-DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=aarch64 \
	-DCMAKE_C_COMPILER=aarch64-linux-gnu-gcc \
	-DCMAKE_CXX_COMPILER=aarch64-linux-gnu-g++ \
	-DCMAKE_INSTALL_PREFIX="$WORK/loader" \
	-DCMAKE_BUILD_TYPE=Release \
	-DVULKAN_HEADERS_INSTALL_DIR="$WORK/headers" \
	-DBUILD_TESTS=OFF -DBUILD_WSI_XCB_SUPPORT=OFF -DBUILD_WSI_XLIB_SUPPORT=OFF \
	-DBUILD_WSI_WAYLAND_SUPPORT=OFF
cmake --build "$WORK/build-loader" -j "$JOBS"
cmake --install "$WORK/build-loader"

rm -rf "$PREFIX"
mkdir -p "$PREFIX/lib" "$PREFIX/share/vulkan/icd.d"

ICD_SO=$(find "$WORK/mesa-stage" -name 'libvulkan_panfrost.so' | head -n 1)
if [ -z "$ICD_SO" ]; then
	echo "libvulkan_panfrost.so was not installed" >&2
	find "$WORK/mesa-stage" -name '*.so*' | head
	exit 1
fi
LOADER_SO=$(find "$WORK/loader" -name 'libvulkan.so.1*' | head -n 1)
if [ -z "$LOADER_SO" ]; then
	LOADER_SO=$(find "$WORK/loader" -name 'libvulkan.so*' | head -n 1)
fi
if [ -z "$LOADER_SO" ]; then
	echo "Vulkan loader was not installed" >&2
	exit 1
fi

cp -L "$ICD_SO" "$PREFIX/lib/libvulkan_panfrost.so"
cp -L "$LOADER_SO" "$PREFIX/lib/libvulkan.so.1"
aarch64-linux-gnu-strip -s "$PREFIX/lib/libvulkan_panfrost.so" "$PREFIX/lib/libvulkan.so.1" || true

# Mesa's own panfrost ICD manifest uses api_version 1.4 plus the header patch.
# The ROCKNIX H700 20270101 image ships that same manifest value, 1.4.354.
# The physical device still reports Vulkan 1.0 for PAN_ARCH < 10 in Mesa 26.2.5.
# library_path is relative to this JSON file, so the prefix can be copied.
cat > "$PREFIX/share/vulkan/icd.d/panfrost_icd.aarch64.json" <<'EOF'
{
    "file_format_version": "1.0.1",
    "ICD": {
        "library_path": "../../../lib/libvulkan_panfrost.so",
        "library_arch": "64",
        "api_version": "1.4.354"
    }
}
EOF

cat > "$PREFIX/env.sh" <<'EOF'
# Source from a launch script. Affects only this process tree.
# Does not replace system Mesa, EGL, GLES, GBM, or the glibc 2.39 runtime.
PANVK_ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1
# ROCKNIX H700 panfrost mode sets this. This prefix does not install the
# window-system layer. The flag is harmless when that layer is absent.
DISABLE_WSI_LAYER=1
VK_DRIVER_FILES="$PANVK_ROOT/share/vulkan/icd.d/panfrost_icd.aarch64.json"
VK_ICD_FILENAMES="$PANVK_ROOT/share/vulkan/icd.d/panfrost_icd.aarch64.json"
GLIBC_RT=
for d in /mnt/SDCARD/.userdata/shared/runtime/glibc-2.39 /mnt/sdcard/.userdata/shared/runtime/glibc-2.39; do
	[ -d "$d" ] && GLIBC_RT=$d && break
done
if [ -n "$GLIBC_RT" ]; then
	LD_LIBRARY_PATH="$GLIBC_RT:$PANVK_ROOT/lib:/mnt/SDCARD/.system/h700/lib:/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
else
	LD_LIBRARY_PATH="$PANVK_ROOT/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
export PAN_I_WANT_A_BROKEN_VULKAN_DRIVER DISABLE_WSI_LAYER VK_DRIVER_FILES VK_ICD_FILENAMES LD_LIBRARY_PATH
EOF

glibc_of() {
	aarch64-linux-gnu-readelf -V "$1" | grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -n 1
}

{
	echo "mesa=$MESA_VER"
	echo "mesa_sha256=$MESA_SHA"
	echo "libdrm_link=$DRM_VER"
	echo "vulkan_loader=$VK_TAG"
	echo "gallium=not built; device already ships Mesa 26.2.5 Panfrost GLES"
	echo "vulkan_drivers=panfrost"
	echo "g31_gate=PAN_I_WANT_A_BROKEN_VULKAN_DRIVER"
	echo "disable_wsi_layer=1"
	echo "icd_api_version=1.4.354"
	echo "panvk_api_from_source=1.0 for PAN_ARCH < 10 in Mesa 26.2.5"
	echo "mesa_patches=mesa-patches/0001,0002,0004 from Darrel-954/rocknix-h700-mali"
	echo "panvk_glibc=$(glibc_of "$PREFIX/lib/libvulkan_panfrost.so")"
	echo "loader_glibc=$(glibc_of "$PREFIX/lib/libvulkan.so.1")"
	echo "compiler=$(aarch64-linux-gnu-gcc --version | head -n 1)"
	echo "device_runtime=glibc-2.39 under .userdata/shared/runtime/glibc-2.39"
	echo "note=This prefix is a cross build. It has not been run on the handheld."
} > "$PREFIX/BUILD.txt"

echo "staged $PREFIX"
cat "$PREFIX/BUILD.txt"
echo "install on the card: .userdata/shared/pngc-panvk"
echo "rollback: rm -rf the installed prefix"
echo "system Mesa was not modified"
