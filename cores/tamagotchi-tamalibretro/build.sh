#!/bin/bash
# Builds tamalibretro_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/tamagotchi-tamalibretro
[ -d "$SRC/.git" ] || git clone -q https://github.com/celerizer/TamaLIBretro "$SRC"
git -C "$SRC" checkout -q -f ea8dd612eaab375a04f976149dc693cb5d208b27
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/tamagotchi-tamalibretro.log" 2>&1 || { grep -m5 -A5 error "$WORK/tamagotchi-tamalibretro.log"; exit 1; }
finish "$SRC/tamalibretro_libretro.so" "$HOME_/out/tamalibretro_libretro.so"
