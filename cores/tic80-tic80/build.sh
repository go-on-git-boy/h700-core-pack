#!/bin/bash
# Builds tic80_libretro.so for the H700. Needs git, cmake, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/tic80-tic80; P=$PWD/cores/tic80-tic80
[ -d "$SRC/.git" ] || git clone -q https://github.com/nesbox/TIC-80 "$SRC"
git -C "$SRC" checkout -q -f ae1195a9d0fbda243bf0ebd861d6876d072a979e
git -C "$SRC" submodule update -q --init --recursive --force --depth 1
git -C "$SRC" clean -q -ffdx; git -C "$SRC" submodule foreach -q --recursive git clean -q -ffdx
# The second patch is for the Lua inside TIC-80
git -C "$SRC" apply "$P/h700.patch"; git -C "$SRC/vendor/lua" apply "$P/h700-lua.patch"
F="-DLUA_JIT_A64 -ffile-prefix-map=$SRC=."
cmake -S "$SRC" -B "$WORK/tic80-tic80-build" -DCMAKE_TOOLCHAIN_FILE="$TC/plain.cmake" "-DCMAKE_C_FLAGS=$F" "-DCMAKE_CXX_FLAGS=$F" \
	-DBUILD_PLAYER=OFF -DBUILD_PRO=OFF -DBUILD_SDL=OFF -DBUILD_TOOLS=OFF -DBUILD_TOUCH_INPUT=OFF -DBUILD_STATIC=ON -DBUILD_WITH_ALL=OFF \
	-DBUILD_WITH_LUA=ON -DBUILD_WITH_MOON=ON -DBUILD_WITH_FENNEL=ON -DBUILD_WITH_WREN=ON -DBUILD_WITH_WASM=ON -DBUILD_WITH_SQUIRREL=ON -DBUILD_WITH_PYTHON=ON -DBUILD_WITH_JS=ON \
	-DBUILD_WITH_RUBY=OFF -DBUILD_WITH_YUE=OFF -DBUILD_WITH_SCHEME=OFF -DBUILD_WITH_JANET=OFF -DBUILD_LIBRETRO=ON -DBUILD_EDITORS=OFF -DCMAKE_BUILD_TYPE=Release > "$WORK/tic80-tic80-cmake.log" 2>&1 || { tail -20 "$WORK/tic80-tic80-cmake.log"; exit 1; }
make -C "$WORK/tic80-tic80-build" -j"$(nproc)" tic80_libretro > "$WORK/tic80-tic80.log" 2>&1 || { grep -m5 -A5 error "$WORK/tic80-tic80.log"; exit 1; }
finish "$(find "$WORK/tic80-tic80-build" "$SRC" -name tic80_libretro.so | head -1)" "$PWD/out/tic80_libretro.so"
