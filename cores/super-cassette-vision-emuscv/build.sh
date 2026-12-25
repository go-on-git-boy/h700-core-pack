#!/bin/bash
# Builds emuscv_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/super-cassette-vision-emuscv
[ -d "$SRC/.git" ] || git clone -q https://gitlab.com/MaaaX-EmuSCV/libretro-emuscv "$SRC"
git -C "$SRC" checkout -q -f 33900ce24f45c429b533fdae7844e04d64a9a1b9
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/super-cassette-vision-emuscv.log" 2>&1 || { grep -m5 -A5 error "$WORK/super-cassette-vision-emuscv.log"; exit 1; }
finish "$SRC/emuscv_libretro.so" "$HOME_/out/emuscv_libretro.so"
