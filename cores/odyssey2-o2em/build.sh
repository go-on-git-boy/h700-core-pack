#!/bin/bash
# Builds o2em_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/odyssey2-o2em
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/libretro-o2em "$SRC"
git -C "$SRC" checkout -q -f 14629e951febf3ff15d3ecb47cc8b4d010e8f535
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/odyssey2-o2em.log" 2>&1 || { grep -m5 -A5 error "$WORK/odyssey2-o2em.log"; exit 1; }
finish "$SRC/o2em_libretro.so" "$HOME_/out/o2em_libretro.so"
