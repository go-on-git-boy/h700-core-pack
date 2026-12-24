#!/bin/bash
# Builds b2_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/bbc-b2
fetch "$SRC" https://github.com/zoltanvb/b2-libretro 13a9eb9d3c1edf84c0af79f009050a3a9a3a0a09 "$PWD/cores/bbc-b2/h700.patch"
make -C "$SRC/src/libretro" -j"$(nproc)" platform=unix CC="$TC/plain-cc" CXX="$TC/plain-c++" TRACE=0 > "$WORK/bbc-b2.log" 2>&1 || { grep -m5 -A5 error "$WORK/bbc-b2.log"; exit 1; }
finish "$SRC/src/libretro/b2_libretro.so" "$PWD/out/b2_libretro.so"
