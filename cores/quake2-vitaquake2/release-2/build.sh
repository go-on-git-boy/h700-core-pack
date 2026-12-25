#!/bin/bash
# Builds vitaquake2_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../../.."
. scripts/toolchain.sh
SRC=$WORK/quake2-release-2
fetch "$SRC" https://github.com/libretro/vitaquake2 dcacaf52c22f5bc669dad457f038152fdf277953 "$PWD/cores/quake2-vitaquake2/release-2/h700.patch"
export SOURCE_DATE_EPOCH=1798000000 # the date in the version text, so that every build gives the same file
# SMALL_SCREEN: the picture size starts at 320 x 240
make -C "$SRC" -j"$(nproc)" platform=unix SMALL_SCREEN=1 CC="$TC/plain-cc" CXX="$TC/plain-c++" LD="$TC/plain-c++" > "$WORK/quake2-release-2.log" 2>&1 || { grep -m5 -A5 error "$WORK/quake2-release-2.log"; exit 1; }
finish "$SRC/vitaquake2_libretro.so" "$PWD/out/quake2-release-2/vitaquake2_libretro.so"
