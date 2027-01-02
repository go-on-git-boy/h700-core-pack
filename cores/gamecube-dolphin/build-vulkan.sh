#!/bin/bash
# Builds dolphin_vulkan_libretro.so for the H700. Same pinned Dolphin as build.sh.
# Applies h700.patch, then benchmark.patch, then opt.patch, then pngc-vulkan.patch.
# The GLES build in build.sh is unchanged and still passes ENABLE_VULKAN=OFF.
# Needs the same tools as build.sh. Vulkan headers come from Dolphin's own tree.
# The core dlopens the Vulkan loader; this script does not link libvulkan.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
cd "$HERE/../.."
WORK=${WORK:-$PWD/build-vulkan}; OUT=${OUT:-$PWD/out}
mkdir -p "$WORK" "$OUT"; WORK=$(cd "$WORK" && pwd); OUT=$(cd "$OUT" && pwd)
SRC=$WORK/gamecube-dolphin B=$WORK/gamecube-dolphin-build
COMMIT=28d9a231d98ebafd5f75bb5c5842bc2ac1796f55
if [ ! -d "$SRC/.git" ]; then
	git init -q "$SRC"
	git -C "$SRC" remote add origin https://github.com/libretro/dolphin
fi
git -C "$SRC" cat-file -e $COMMIT 2>/dev/null || git -C "$SRC" fetch -q --depth 1 origin $COMMIT
git -C "$SRC" checkout -q -f $COMMIT
git -C "$SRC" clean -q -fd
git -C "$SRC" config --file .gitmodules --get-regexp 'path$' | cut -d' ' -f2 | grep -vE 'Externals/(FFmpeg-bin|Qt|gtest|libadrenotools|wil)$' |
	xargs git -C "$SRC" submodule update -q --init --recursive --depth 1 --
git -C "$SRC" apply "$HERE/h700.patch"
git -C "$SRC" apply "$HERE/benchmark.patch"
git -C "$SRC" apply "$HERE/opt.patch"
git -C "$SRC" apply "$HERE/pngc-vulkan.patch"

mkdir -p "$WORK/egl"
grep -hoE '\begl[A-Z][A-Za-z0-9]+\b' /usr/include/EGL/egl.h | sort -u | sed 's/.*/void &(void) {}/' |
	aarch64-linux-gnu-gcc -shared -nostdlib -fPIC -w -x c - -Wl,-soname,libEGL.so.1 -o "$WORK/egl/libEGL.so"
mkdir -p "$WORK/egl/include"; for d in EGL KHR; do cp -r "/usr/include/$d" "$WORK/egl/include/"; done
cat > "$WORK/egl/aarch64.cmake" <<-T
	set(CMAKE_SYSTEM_NAME Linux)
	set(CMAKE_SYSTEM_PROCESSOR aarch64)
	set(CMAKE_C_COMPILER aarch64-linux-gnu-gcc)
	set(CMAKE_CXX_COMPILER aarch64-linux-gnu-g++)
	set(CMAKE_FIND_ROOT_PATH /usr/aarch64-linux-gnu)
	set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
	set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
T
FLAGS="-mcpu=cortex-a53 -ffile-prefix-map=$WORK/="
OFF=; for o in ENABLE_X11 ENABLE_QT ENABLE_NOGUI ENABLE_CLI_TOOL ENABLE_TESTS ENABLE_LLVM ENABLE_CUBEB USE_UPNP USE_DISCORD_PRESENCE USE_MGBA ENABLE_AUTOUPDATE USE_RETRO_ACHIEVEMENTS \
	ENABLE_ANALYTICS ENCODE_FRAMEDUMPS ENABLE_SDL ENABLE_HWDB ENABLE_EVDEV ENABLE_ALSA ENABLE_PULSEAUDIO USE_SYSTEM_LIBS; do OFF="$OFF -D$o=OFF"; done
cmake -S "$SRC" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$WORK/egl/aarch64.cmake" -DCMAKE_BUILD_TYPE=Release -DLIBRETRO=ON -DENABLE_EGL=ON -DENABLE_VULKAN=ON -DCMAKE_SKIP_RPATH=ON $OFF \
	-DEGL_LIBRARIES="$WORK/egl/libEGL.so" -DEGL_INCLUDE_DIR="$WORK/egl/include" "-DCMAKE_C_FLAGS=$FLAGS" "-DCMAKE_CXX_FLAGS=$FLAGS" > "$WORK/gamecube-dolphin-cmake.log" 2>&1 || { tail -30 "$WORK/gamecube-dolphin-cmake.log"; exit 1; }
ninja -C "$B" dolphin_libretro > "$WORK/gamecube-dolphin.log" 2>&1 || { grep -m5 -A5 error: "$WORK/gamecube-dolphin.log"; exit 1; }
aarch64-linux-gnu-strip -s -o "$OUT/dolphin_vulkan_libretro.so" "$(find "$B" -name dolphin_libretro.so | head -1)"
echo "$OUT/dolphin_vulkan_libretro.so: needs $(readelf -d "$OUT/dolphin_vulkan_libretro.so" | sed -n 's/.*NEEDED.*\[\(.*\)\]/\1/p' | tr '\n' ' ')and $(readelf -V "$OUT/dolphin_vulkan_libretro.so" | grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -1)"
