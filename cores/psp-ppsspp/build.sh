#!/bin/bash
# Builds ppsspp_libretro.so for the H700. Needs git, make and python3-venv, cmake and the OpenGL ES headers.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/psp-release-3
fetch "$SRC" https://github.com/hrydgard/ppsspp facf1f401c5fe1cf56c66463352c80ec1f2f7419 "$PWD/cores/psp-ppsspp/h700.patch"
git -C "$SRC" submodule update -q --init --recursive
export SOURCE_DATE_EPOCH=1798164611 # the date in a version text, so that every build gives the same file
gl_standins
cmake -S "$SRC" -B "$WORK/psp-release-3-build" -DCMAKE_TOOLCHAIN_FILE="$TC/plain.cmake" -DCMAKE_BUILD_TYPE=Release -DLIBRETRO=ON -DUSING_GLES2=ON -DUSING_X11_VULKAN=OFF "-DCMAKE_SHARED_LINKER_FLAGS=-L$WORK/gl $TC/dso.o" > "$WORK/psp-release-3-cmake.log" 2>&1 || { tail -20 "$WORK/psp-release-3-cmake.log"; exit 1; }
make -C "$WORK/psp-release-3-build" -j"$(nproc)" ppsspp_libretro > "$WORK/psp-release-3.log" 2>&1 || { grep -m5 -A5 error "$WORK/psp-release-3.log"; exit 1; }
GL_LINKED=1 finish "$(find "$WORK/psp-release-3-build" -name ppsspp_libretro.so | head -1)" "$PWD/out/ppsspp_libretro.so"
