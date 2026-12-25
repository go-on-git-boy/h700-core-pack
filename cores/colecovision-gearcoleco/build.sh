#!/bin/bash
# Builds gearcoleco_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/colecovision-gearcoleco
[ -d "$SRC/.git" ] || git clone -q https://github.com/drhelius/Gearcoleco "$SRC"
git -C "$SRC" checkout -q -f 7713b0707e40f5c68552f9ade968927322eae6cd
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/colecovision-gearcoleco/h700.patch"
cd "$SRC/platforms/libretro"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/colecovision-gearcoleco.log" 2>&1 || { grep -m5 -A5 error "$WORK/colecovision-gearcoleco.log"; exit 1; }
finish "$SRC/platforms/libretro/gearcoleco_libretro.so" "$HOME_/out/gearcoleco_libretro.so"
