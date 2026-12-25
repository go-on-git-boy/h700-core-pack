#!/bin/bash
# Builds x1_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/x1-xmil
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/xmil-libretro "$SRC"
git -C "$SRC" checkout -q -f b04001664e6f2620e04bc5408b3decda4a185f54
git -C "$SRC" clean -q -fdx
cd "$SRC/libretro"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/x1-xmil.log" 2>&1 || { grep -m5 -A5 error "$WORK/x1-xmil.log"; exit 1; }
finish "$SRC/libretro/x1_libretro.so" "$HOME_/out/x1_libretro.so"
