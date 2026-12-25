#!/bin/bash
# Builds vecx_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/vectrex-vecx
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/libretro-vecx "$SRC"
git -C "$SRC" checkout -q -f 51a5611a5ba45e1a1ab00fe91dc7cb098a970acd
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/vectrex-vecx.log" 2>&1 || { grep -m5 -A5 error "$WORK/vectrex-vecx.log"; exit 1; }
finish "$SRC/vecx_libretro.so" "$HOME_/out/vecx_libretro.so"
