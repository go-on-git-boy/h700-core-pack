#!/bin/bash
# Builds jollycv_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/creativision-jollycv
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/jollycv "$SRC"
git -C "$SRC" checkout -q -f 2790d59c7194d29e83f8603ffd7e9da17f11575e
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/creativision-jollycv/h700.patch"
cd "$SRC/libretro"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/creativision-jollycv.log" 2>&1 || { grep -m5 -A5 error "$WORK/creativision-jollycv.log"; exit 1; }
finish "$SRC/libretro/jollycv_libretro.so" "$HOME_/out/jollycv_libretro.so"
