#!/bin/bash
# Builds mu_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/palm-mu
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/Mu "$SRC"
git -C "$SRC" checkout -q -f afaeb157b8ba38a4a9bdf426ba663f7efb2cc6f8
git -C "$SRC" clean -q -fdx
cd "$SRC/libretroBuildSystem"
make -f Makefile -j"$(nproc)" platform=unix LIBM="-lm -lc++" CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/palm-mu.log" 2>&1 || { grep -m5 -A5 error "$WORK/palm-mu.log"; exit 1; }
finish "$SRC/libretroBuildSystem/mu_libretro.so" "$HOME_/out/mu_libretro.so"
