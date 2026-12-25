#!/bin/bash
# Builds galaksija_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/galaksija-galaksija
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/galaxy-libretro "$SRC"
git -C "$SRC" checkout -q -f 185758296c17f59cba832511139381a197986474
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/galaksija-galaksija.log" 2>&1 || { grep -m5 -A5 error "$WORK/galaksija-galaksija.log"; exit 1; }
finish "$SRC/galaksija_libretro.so" "$HOME_/out/galaksija_libretro.so"
