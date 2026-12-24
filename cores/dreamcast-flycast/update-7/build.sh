#!/bin/bash
# Builds flycast_libretro.so for the H700. Needs git, cmake, ninja, python3-venv, binutils and the OpenGL ES headers.
cd "$(dirname "$0")/../../.."
. scripts/toolchain.sh
SRC=$WORK/flycast-7
fetch "$SRC" https://github.com/flyinghead/flycast 6c97987589022eb883dcdc02c02ed69f1c44d247 "$PWD/cores/dreamcast-flycast/update-7/h700.patch"
# Only the parts that a libretro core is made of
git -C "$SRC" submodule update -q --init --recursive -- core/deps/libchdr core/deps/rcheevos core/deps/asio \
	core/deps/libjuice core/deps/websocketpp core/deps/tinygettext core/deps/glslang core/deps/Vulkan-Headers core/deps/VulkanMemoryAllocator
cmake -S "$SRC" -B "$WORK/flycast-7-build" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TC/toolchain.cmake" -DCMAKE_BUILD_TYPE=Release \
	-DLIBRETRO=ON -DUSE_GLES=ON -DUSE_VULKAN=OFF -DUSE_BREAKPAD=OFF -DUSE_LUA=OFF -DUSE_OPENMP=OFF -DUSE_HOST_LIBZIP=OFF \
	-DUSE_DISCORD=OFF -DCMAKE_SHARED_LINKER_FLAGS="$TC/dso.o" > "$WORK/flycast-7-cmake.log" || { tail -20 "$WORK/flycast-7-cmake.log"; exit 1; }
ninja -C "$WORK/flycast-7-build" > "$WORK/flycast-7-ninja.log" || { grep -m5 -A5 'error' "$WORK/flycast-7-ninja.log"; exit 1; }
finish "$WORK/flycast-7-build/flycast_libretro.so" "$PWD/out/flycast-update-7/flycast_libretro.so"
