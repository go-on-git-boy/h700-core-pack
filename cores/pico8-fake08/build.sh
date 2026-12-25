#!/bin/bash
# Builds fake08_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/pico8-fake08
[ -d "$SRC/.git" ] || git clone -q https://github.com/jtothebell/fake-08 "$SRC"
git -C "$SRC" checkout -q -f 814991a2571ad3970e386cef48f3b148aa1c27b9
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --force -- libs/z8lua
git -C "$SRC/libs/z8lua" clean -q -fdx
# The patch also changes the submodule, so it is put in after it
patch -s -p1 -d "$SRC" < cores/pico8-fake08/h700.patch
make -C "$SRC/platform/libretro" -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." > "$WORK/pico8-fake08.log" 2>&1 || { grep -m5 -A5 error "$WORK/pico8-fake08.log"; exit 1; }
finish "$SRC/platform/libretro/fake08_libretro.so" "$PWD/out/fake08_libretro.so"
