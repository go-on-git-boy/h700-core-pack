#!/bin/bash
# Builds bluemsx_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/msx-bluemsx
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/blueMSX-libretro "$SRC"
git -C "$SRC" checkout -q -f 75de53a3c851e1e951f09add6b59314cdf06b46b
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/msx-bluemsx/h700.patch"
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/msx-bluemsx.log" 2>&1 || { grep -m5 -A5 error "$WORK/msx-bluemsx.log"; exit 1; }
finish "$SRC/bluemsx_libretro.so" "$HOME_/out/bluemsx_libretro.so"
