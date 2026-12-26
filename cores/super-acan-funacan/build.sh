#!/bin/bash
# Builds funacan_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/super-acan-funacan
[ -d "$SRC/.git" ] || git clone -q https://github.com/grgoruzicanin/funacan-libretro "$SRC"
git -C "$SRC" checkout -q -f 7517ca0727d79dee9bbf2af34749cde40ea89f46
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/super-acan-funacan/h700.patch"
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/super-acan-funacan.log" 2>&1 || { grep -m5 -A5 error "$WORK/super-acan-funacan.log"; exit 1; }
finish "$SRC/funacan_libretro.so" "$HOME_/out/funacan_libretro.so"
