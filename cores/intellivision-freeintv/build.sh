#!/bin/bash
# Builds freeintv_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/intellivision-freeintv
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/FreeIntv "$SRC"
git -C "$SRC" checkout -q -f 73d7dc863e0cadc798c0cdf110901dd0a0ed8c36
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/intellivision-freeintv.log" 2>&1 || { grep -m5 -A5 error "$WORK/intellivision-freeintv.log"; exit 1; }
finish "$SRC/freeintv_libretro.so" "$HOME_/out/freeintv_libretro.so"
