#!/bin/bash
# Builds a5200_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/atari5200-a5200
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/a5200 "$SRC"
git -C "$SRC" checkout -q -f 40c6f2f1ad4a3145b328d5baaf010fae6c7e752b
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/atari5200-a5200/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/atari5200-a5200.log" 2>&1 || { grep -m5 -A5 error "$WORK/atari5200-a5200.log"; exit 1; }
finish "$SRC/a5200_libretro.so" "$HOME_/out/a5200_libretro.so"
