#!/bin/bash
# Builds uzem_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/uzebox-uzem
fetch "$SRC" https://github.com/libretro/libretro-uzem d991ee94547c8294abc1c4cb73d63116aa58b5bc "$PWD/cores/uzebox-uzem/h700.patch"
make -C "$SRC" -j"$(nproc)" platform=unix CC="$TC/plain-cc" CXX="$TC/plain-c++" LD="$TC/plain-c++" > "$WORK/uzebox-uzem.log" 2>&1 || { grep -m5 -A5 error "$WORK/uzebox-uzem.log"; exit 1; }
finish "$SRC/uzem_libretro.so" "$PWD/out/uzem_libretro.so"
