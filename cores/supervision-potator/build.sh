#!/bin/bash
# Builds potator_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/supervision-potator
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/potator "$SRC"
git -C "$SRC" checkout -q -f 227c5f6f3ce74d32e9002ce24c1420288559a860
git -C "$SRC" clean -q -fdx
cd "$SRC/platform/libretro"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/supervision-potator.log" 2>&1 || { grep -m5 -A5 error "$WORK/supervision-potator.log"; exit 1; }
finish "$SRC/platform/libretro/potator_libretro.so" "$HOME_/out/potator_libretro.so"
