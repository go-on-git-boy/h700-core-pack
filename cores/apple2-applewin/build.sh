#!/bin/bash
# Builds applewin_libretro.so for the H700. Needs git, make and python3-venv, cmake and xxd.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/apple2-applewin
fetch "$SRC" https://github.com/audetto/AppleWin 21727fe017b629d21245af9ac150ab233c97b133 "$PWD/cores/apple2-applewin/h700.patch"
# Only for a free font that the screen texts use (Apache License 2.0)
git -C "$SRC" submodule update -q --init -- $(git -C "$SRC" config -f .gitmodules --get-regexp path | awk '$2 ~ /imgui$/ {print $2}')
# The build folder has to be inside the source: the core remembers the way from one to the other
cmake -S "$SRC" -B "$SRC/build" -DCMAKE_TOOLCHAIN_FILE="$TC/plain.cmake" -DBUILD_LIBRETRO=ON -DSTATIC_LINKING=ON -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_POSITION_INDEPENDENT_CODE=ON "-DCMAKE_C_FLAGS=-I$SRC/zlib -I$SRC/build/zlib" "-DCMAKE_CXX_FLAGS=-I$SRC/zlib -I$SRC/build/zlib" > "$WORK/apple2-applewin-cmake.log" 2>&1 || { tail -20 "$WORK/apple2-applewin-cmake.log"; exit 1; }
make -C "$SRC/build" -j"$(nproc)"  > "$WORK/apple2-applewin.log" 2>&1 || { grep -m5 -A5 error "$WORK/apple2-applewin.log"; exit 1; }
finish "$(find "$SRC/build" -name applewin_libretro.so | head -1)" "$PWD/out/applewin_libretro.so"
