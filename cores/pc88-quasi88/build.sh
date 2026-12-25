#!/bin/bash
# Builds quasi88_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/pc88-quasi88
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/quasi88-libretro "$SRC"
git -C "$SRC" checkout -q -f f1a4c794db12206c8b399e95b3a4285ca3a05443
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/pc88-quasi88.log" 2>&1 || { grep -m5 -A5 error "$WORK/pc88-quasi88.log"; exit 1; }
finish "$SRC/quasi88_libretro.so" "$HOME_/out/quasi88_libretro.so"
