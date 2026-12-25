#!/bin/bash
# Builds mednafen_supergrafx_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/supergrafx-beetle
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/beetle-supergrafx-libretro "$SRC"
git -C "$SRC" checkout -q -f 9c11dcd213a79d57d2c86313971631af801f2cdc
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/supergrafx-beetle.log" 2>&1 || { grep -m5 -A5 error "$WORK/supergrafx-beetle.log"; exit 1; }
finish "$SRC/mednafen_supergrafx_libretro.so" "$HOME_/out/mednafen_supergrafx_libretro.so"
