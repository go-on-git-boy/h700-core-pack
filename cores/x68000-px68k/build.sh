#!/bin/bash
# Builds px68k_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/x68000-px68k
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/px68k-libretro "$SRC"
git -C "$SRC" checkout -q -f d61c37ba7d744137642d0f871fd2296ac3337527
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/x68000-px68k.log" 2>&1 || { grep -m5 -A5 error "$WORK/x68000-px68k.log"; exit 1; }
finish "$SRC/px68k_libretro.so" "$HOME_/out/px68k_libretro.so"
