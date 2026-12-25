#!/bin/bash
# Builds mednafen_vb_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/virtual-boy-beetle
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/beetle-vb-libretro "$SRC"
git -C "$SRC" checkout -q -f 3d8052cfee21bf3987545edc684c37f150155d4f
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/virtual-boy-beetle/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/virtual-boy-beetle.log" 2>&1 || { grep -m5 -A5 error "$WORK/virtual-boy-beetle.log"; exit 1; }
finish "$SRC/mednafen_vb_libretro.so" "$HOME_/out/mednafen_vb_libretro.so"
