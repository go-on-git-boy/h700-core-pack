#!/bin/bash
# Builds geargrafx_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/laseractive-geargrafx
fetch "$SRC" https://github.com/drhelius/Geargrafx 3765098406325e72218d2ae88f524bb67f694e8c "$PWD/cores/laseractive-geargrafx/h700.patch"
make -C "$SRC/platforms/libretro" -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/laseractive-geargrafx.log" 2>&1 || { grep -m5 -A5 error "$WORK/laseractive-geargrafx.log"; exit 1; }
finish "$SRC/platforms/libretro/geargrafx_libretro.so" "$PWD/out/geargrafx_libretro.so"
