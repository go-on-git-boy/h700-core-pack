#!/bin/bash
# Builds atari800_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/atari800-atari800
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/libretro-atari800 "$SRC"
git -C "$SRC" checkout -q -f 6e9be66945185083ad5eb58c19c22383a54b9f41
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/atari800-atari800.log" 2>&1 || { grep -m5 -A5 error "$WORK/atari800-atari800.log"; exit 1; }
finish "$SRC/atari800_libretro.so" "$HOME_/out/atari800_libretro.so"
