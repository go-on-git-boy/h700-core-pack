#!/bin/bash
# Builds bk_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/bk0010-bk
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/bk-emulator "$SRC"
git -C "$SRC" checkout -q -f 92042a753289cedf05e7e6bd8e75849f83e48966
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/bk0010-bk.log" 2>&1 || { grep -m5 -A5 error "$WORK/bk0010-bk.log"; exit 1; }
finish "$SRC/bk_libretro.so" "$HOME_/out/bk_libretro.so"
