#!/bin/bash
# Builds dolphin_libretro.so for the H700. Needs git, cmake, ninja-build, g++-aarch64-linux-gnu (version 13 or newer), pkg-config and libegl-dev.
# Not Zig like the other cores: the versions that ran on the handheld so far were made with this compiler.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
cd "$HERE/../.."
WORK=${WORK:-$PWD/build}; OUT=${OUT:-$PWD/out}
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
# only the parts by others that this build uses
git -C "$SRC" config --file .gitmodules --get-regexp 'path$' | cut -d' ' -f2 | grep -vE 'Externals/(FFmpeg-bin|Qt|gtest|libadrenotools|wil)$' |
	xargs git -C "$SRC" submodule update -q --init --recursive --depth 1 --
git -C "$SRC" apply "$HERE/h700.patch"
git -C "$SRC" apply "$HERE/benchmark.patch"
if [ -f "$HERE/opt.patch" ]; then
	git -C "$SRC" apply "$HERE/opt.patch"
fi

# a stand-in for libEGL, only for linking. On the handheld the firmware's own one is used.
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
PGO=${PNGC_PGO:-off}
PROFILE=${PNGC_PROFILE_DIR:-$WORK/pngc-gcda}
LTO=
if [ "$PGO" = generate ]; then
	mkdir -p "$PROFILE"
	FLAGS="$FLAGS -fprofile-generate=$PROFILE"
	LTO=-DENABLE_LTO=ON
elif [ "$PGO" = use ]; then
	FLAGS="$FLAGS -fprofile-use=$PROFILE -fprofile-partial-training -fprofile-correction -Wno-missing-profile -Wno-coverage-mismatch"
	LTO=-DENABLE_LTO=ON
fi
OFF=; for o in ENABLE_VULKAN ENABLE_X11 ENABLE_QT ENABLE_NOGUI ENABLE_CLI_TOOL ENABLE_TESTS ENABLE_LLVM ENABLE_CUBEB USE_UPNP USE_DISCORD_PRESENCE USE_MGBA ENABLE_AUTOUPDATE USE_RETRO_ACHIEVEMENTS \
	ENABLE_ANALYTICS ENCODE_FRAMEDUMPS ENABLE_SDL ENABLE_HWDB ENABLE_EVDEV ENABLE_ALSA ENABLE_PULSEAUDIO USE_SYSTEM_LIBS; do OFF="$OFF -D$o=OFF"; done
cmake -S "$SRC" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$WORK/egl/aarch64.cmake" -DCMAKE_BUILD_TYPE=Release -DLIBRETRO=ON -DENABLE_EGL=ON -DCMAKE_SKIP_RPATH=ON $OFF $LTO \
	-DEGL_LIBRARIES="$WORK/egl/libEGL.so" -DEGL_INCLUDE_DIR="$WORK/egl/include" "-DCMAKE_C_FLAGS=$FLAGS" "-DCMAKE_CXX_FLAGS=$FLAGS" > "$WORK/gamecube-dolphin-cmake.log" 2>&1 || { tail -20 "$WORK/gamecube-dolphin-cmake.log"; exit 1; }
ninja -C "$B" dolphin_libretro > "$WORK/gamecube-dolphin.log" 2>&1 || { grep -m5 -A5 error: "$WORK/gamecube-dolphin.log"; exit 1; }
aarch64-linux-gnu-strip -s -o "$OUT/dolphin_libretro.so" "$(find "$B" -name dolphin_libretro.so | head -1)"
echo "$OUT/dolphin_libretro.so: needs $(readelf -d "$OUT/dolphin_libretro.so" | sed -n 's/.*NEEDED.*\[\(.*\)\]/\1/p' | tr '\n' ' ')and $(readelf -V "$OUT/dolphin_libretro.so" | grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -1)"
