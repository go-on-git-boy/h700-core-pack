#!/bin/bash
# Builds opera_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/3do-opera
fetch "$SRC" https://github.com/libretro/opera-libretro ad9d717a44076282f059830ddf52f716bbd844d2 "$PWD/cores/3do-opera/h700.patch"
make -C "$SRC" -j"$(nproc)" platform=unix CC="$TC/plain-cc" CXX="$TC/plain-c++" OPT=-O2 > "$WORK/3do-opera.log" 2>&1 || { grep -m5 -A5 error "$WORK/3do-opera.log"; exit 1; }
finish "$SRC/opera_libretro.so" "$PWD/out/opera_libretro.so"
