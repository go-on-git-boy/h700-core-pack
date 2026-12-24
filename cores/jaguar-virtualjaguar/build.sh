#!/bin/bash
# Builds virtualjaguar_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/jaguar-virtualjaguar
fetch "$SRC" https://github.com/libretro/virtualjaguar-libretro 972d654ee509c249c094a485f9297b2a05c94bd7 "$PWD/cores/jaguar-virtualjaguar/h700.patch"
make -C "$SRC" -j"$(nproc)" platform=unix CC="$TC/plain-cc" CXX="$TC/plain-c++" LD="$TC/plain-cc" ARCH=aarch64 > "$WORK/jaguar-virtualjaguar.log" 2>&1 || { grep -m5 -A5 error "$WORK/jaguar-virtualjaguar.log"; exit 1; }
finish "$SRC/virtualjaguar_libretro.so" "$PWD/out/virtualjaguar_libretro.so"
