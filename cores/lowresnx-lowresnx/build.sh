#!/bin/bash
# Builds lowresnx_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/lowresnx-lowresnx
[ -d "$SRC/.git" ] || git clone -q https://github.com/timoinutilis/lowres-nx "$SRC"
git -C "$SRC" checkout -q -f 63d5988f74e1eea2ecd6ea0445a8ce260b0a9822
git -C "$SRC" clean -q -fdx
cd "$SRC/platform/LibRetro"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/lowresnx-lowresnx.log" 2>&1 || { grep -m5 -A5 error "$WORK/lowresnx-lowresnx.log"; exit 1; }
finish "$SRC/platform/LibRetro/lowresnx_libretro.so" "$HOME_/out/lowresnx_libretro.so"
