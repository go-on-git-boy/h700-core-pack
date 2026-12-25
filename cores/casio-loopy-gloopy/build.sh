#!/bin/bash
# Builds gloopy_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/casio-loopy-gloopy
[ -d "$SRC/.git" ] || git clone -q https://github.com/seriamaugenlicher/gloopy "$SRC"
git -C "$SRC" checkout -q -f 0aa8da57698bde74b9ee2831e3824300f996dca4
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/casio-loopy-gloopy.log" 2>&1 || { grep -m5 -A5 error "$WORK/casio-loopy-gloopy.log"; exit 1; }
finish "$SRC/dist/gloopy_libretro.so" "$HOME_/out/gloopy_libretro.so"
