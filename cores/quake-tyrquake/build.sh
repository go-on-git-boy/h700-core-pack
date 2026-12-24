#!/bin/bash
# Builds tyrquake_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/quake-tyrquake
fetch "$SRC" https://github.com/libretro/tyrquake cb8e54fc05570d707b7fb9d1cf7bc249e3051cbe "$PWD/cores/quake-tyrquake/h700.patch"
export SOURCE_DATE_EPOCH=1798000000 # the date in the version text, so that every build gives the same file
make -C "$SRC" -j"$(nproc)" platform=unix CC="$TC/plain-cc" CXX="$TC/plain-c++" > "$WORK/quake-tyrquake.log" 2>&1 || { grep -m5 -A5 error "$WORK/quake-tyrquake.log"; exit 1; }
finish "$SRC/tyrquake_libretro.so" "$PWD/out/tyrquake_libretro.so"
