#!/bin/bash
# Builds gpsp_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/gba-gpsp
# The source is unchanged, so there is no patch
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/gpsp "$SRC"
git -C "$SRC" checkout -q -f b14830e37b4445ad28a07b40d317a6af9785a75f
git -C "$SRC" clean -q -fdx
# platform=arm64 switches on gpSP's own translator to ARM code
make -C "$SRC" -j"$(nproc)" platform=arm64 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/gba-gpsp.log" 2>&1 || { grep -m5 -A5 error "$WORK/gba-gpsp.log"; exit 1; }
finish "$SRC/gpsp_libretro.so" "$PWD/out/gpsp_libretro.so"
