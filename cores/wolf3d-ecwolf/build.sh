#!/bin/bash
# Builds ecwolf_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/wolf3d-ecwolf
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/ecwolf "$SRC"
git -C "$SRC" checkout -q -f 0cccd9a85d7ffa33fb695691a8a5db246606518c
git -C "$SRC" clean -q -fdx
cd "$SRC/src/libretro"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/wolf3d-ecwolf.log" 2>&1 || { grep -m5 -A5 error "$WORK/wolf3d-ecwolf.log"; exit 1; }
finish "$SRC/src/libretro/ecwolf_libretro.so" "$HOME_/out/ecwolf_libretro.so"
