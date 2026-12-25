#!/bin/bash
# Builds pokket_libretro.so for the H700. Needs git, cmake and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/pocketstation-pokket
[ -d "$SRC/.git" ] || git clone -q https://github.com/mentalfoundry/pokket "$SRC"
git -C "$SRC" checkout -q -f 9c33a3fe3e4ca3db3d711f7f96abedda5b154d00
git -C "$SRC" clean -q -fdx
cd "$SRC"
LC=$WORK/libretro-common
[ -d "$LC/.git" ] || git clone -q https://github.com/libretro/libretro-common "$LC"
git -C "$LC" checkout -q -f 0dba3604873f41c37cd166dfb700a335743cc343
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE="$TC/plain.cmake" -DPSEMU_BUILD_DESKTOP=OFF -DPSEMU_BUILD_TESTS=OFF -DFETCHCONTENT_SOURCE_DIR_LIBRETRO-COMMON="$LC" -DCMAKE_C_FLAGS="-ffile-prefix-map=$SRC=." > "$WORK/pocketstation-pokket.log" 2>&1
cmake --build build -j"$(nproc)" --target pokket_libretro >> "$WORK/pocketstation-pokket.log" 2>&1 || { grep -m5 -A5 error "$WORK/pocketstation-pokket.log"; exit 1; }
finish "$(find build -name pokket_libretro.so | head -1)" "$HOME_/out/pokket_libretro.so"
