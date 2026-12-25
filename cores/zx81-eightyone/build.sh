#!/bin/bash
# Builds 81_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/zx81-eightyone
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/81-libretro "$SRC"
git -C "$SRC" checkout -q -f 23d3c04f6b0ad608a70a6a958aa2164952a35444
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -std=c++14 -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/zx81-eightyone.log" 2>&1 || { grep -m5 -A5 error "$WORK/zx81-eightyone.log"; exit 1; }
finish "$SRC/81_libretro.so" "$HOME_/out/81_libretro.so"
