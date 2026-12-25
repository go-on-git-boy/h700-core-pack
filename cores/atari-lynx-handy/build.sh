#!/bin/bash
# Builds handy_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/atari-lynx-handy
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/libretro-handy "$SRC"
git -C "$SRC" checkout -q -f bc55d462f0b2d6b073ea93dc552ebd73cec60fd1
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/atari-lynx-handy/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/atari-lynx-handy.log" 2>&1 || { grep -m5 -A5 error "$WORK/atari-lynx-handy.log"; exit 1; }
finish "$SRC/handy_libretro.so" "$HOME_/out/handy_libretro.so"
