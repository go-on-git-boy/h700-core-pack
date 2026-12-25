#!/bin/bash
# Builds fceumm_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/nes-fceumm
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/libretro-fceumm "$SRC"
git -C "$SRC" checkout -q -f fb919fb6fa881aaa6279b765d480220579e5c606
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/nes-fceumm/h700.patch"
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/nes-fceumm.log" 2>&1 || { grep -m5 -A5 error "$WORK/nes-fceumm.log"; exit 1; }
finish "$SRC/fceumm_libretro.so" "$HOME_/out/fceumm_libretro.so"
