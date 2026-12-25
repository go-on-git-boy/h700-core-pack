#!/bin/bash
# Builds geolith_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/neo-geo-geolith
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/geolith-libretro "$SRC"
git -C "$SRC" checkout -q -f b165a0dfbfcb3b048f6da3f61cbeab2cc57f9a43
git -C "$SRC" clean -q -fdx
cd "$SRC/libretro"
# zlib's functions come from miniz, which is in the source
echo '#include "miniz.h"' > ../deps/miniz/zlib.h
make -f Makefile -j"$(nproc)" platform=unix LIBS=-lm CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/neo-geo-geolith.log" 2>&1 || { grep -m5 -A5 error "$WORK/neo-geo-geolith.log"; exit 1; }
finish "$SRC/libretro/geolith_libretro.so" "$HOME_/out/geolith_libretro.so"
