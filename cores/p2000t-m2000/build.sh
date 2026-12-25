#!/bin/bash
# Builds m2000_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/p2000t-m2000
fetch "$SRC" https://github.com/p2000t/M2000 dd0e04b12526e79ffd4dec27ba8969f36a627e9d "$PWD/cores/p2000t-m2000/h700.patch"
make -C "$SRC/src/libretro" -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." > "$WORK/p2000t-m2000.log" 2>&1 || { grep -m5 -A5 error "$WORK/p2000t-m2000.log"; exit 1; }
finish "$SRC/src/libretro/m2000_libretro.so" "$PWD/out/m2000_libretro.so"
