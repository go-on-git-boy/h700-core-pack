#!/bin/bash
# Builds vemulator_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/dreamcast-vmu-vemulator
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/vemulator-libretro "$SRC"
git -C "$SRC" checkout -q -f 27a062f6ae532e5028e4fb54f523cc689e78146a
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/dreamcast-vmu-vemulator.log" 2>&1 || { grep -m5 -A5 error "$WORK/dreamcast-vmu-vemulator.log"; exit 1; }
finish "$SRC/vemulator_libretro.so" "$HOME_/out/vemulator_libretro.so"
