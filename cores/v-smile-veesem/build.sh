#!/bin/bash
# Builds veesem_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/v-smile-veesem
fetch "$SRC" https://github.com/sp1187/veesem 42fb8f07e7418f16ccfb7364127aef2217dda641 "$PWD/cores/v-smile-veesem/h700.patch"
# the header of the libretro interface
[ -d "$WORK/libretro-common/.git" ] || git clone -q https://github.com/libretro/libretro-common "$WORK/libretro-common"
git -C "$WORK/libretro-common" show 0dba3604873f41c37cd166dfb700a335743cc343:include/libretro.h > "$SRC/libretro/libretro.h"
make -C "$SRC/libretro" -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/v-smile-veesem.log" 2>&1 || { grep -m5 -A5 error "$WORK/v-smile-veesem.log"; exit 1; }
finish "$SRC/libretro/veesem_libretro.so" "$PWD/out/veesem_libretro.so"
