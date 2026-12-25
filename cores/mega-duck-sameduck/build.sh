#!/bin/bash
# Builds sameduck_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/mega-duck-sameduck
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/sameduck "$SRC"
git -C "$SRC" checkout -q -f 040e19c379f00dae10afe0eb0c1b2b019b985bbe
git -C "$SRC" clean -q -fdx
cd "$SRC/libretro"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/mega-duck-sameduck.log" 2>&1 || { grep -m5 -A5 error "$WORK/mega-duck-sameduck.log"; exit 1; }
finish "$SRC/libretro/sameduck_libretro.so" "$HOME_/out/sameduck_libretro.so"
