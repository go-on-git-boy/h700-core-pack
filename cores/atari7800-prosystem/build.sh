#!/bin/bash
# Builds prosystem_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/atari7800-prosystem
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/prosystem-libretro "$SRC"
git -C "$SRC" checkout -q -f 8a88014287c7a01cd568067e5a557d0a2b2a051f
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/atari7800-prosystem/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/atari7800-prosystem.log" 2>&1 || { grep -m5 -A5 error "$WORK/atari7800-prosystem.log"; exit 1; }
finish "$SRC/prosystem_libretro.so" "$HOME_/out/prosystem_libretro.so"
