#!/bin/bash
# Builds piece_libretro.so for the H700. Needs git and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/p-ece-piece-emu; OUT=$PWD/out/piece_libretro.so
fetch "$SRC" https://github.com/autch/piece-emu 7396eafbacb71ff30ee3ddfe9d22177d9bbbfc94 "$PWD/cores/p-ece-piece-emu/h700.patch"
cd "$SRC/src"; mkdir -p ../o
# the files that the core's own CMakeLists.txt lists
FILES="libretro/piece_libretro.cpp $(sed -n 's/^ *${CMAKE_SOURCE_DIR}\/\(.*\.cpp\)$/\1/p' libretro/CMakeLists.txt)"
for f in $FILES; do echo "$f"; done | xargs -P"$(nproc)" -I@ sh -c 'o=../o/$(echo @ | tr / _).o; "$0"/plain-c++ -std=c++20 -O3 -DNDEBUG -DPIECE_MINIMAL=1 -fPIC -fvisibility=hidden -fvisibility-inlines-hidden -I. -Icore -Isoc -Iboard -Idebug -Isystem -Ilibretro -c @ -o "$o"' "$TC"
"$TC/plain-c++" -shared -o ../piece_libretro.so $(for f in $FILES; do echo "../o/$(echo "$f" | tr / _).o"; done)
finish "$SRC/piece_libretro.so" "$OUT"
