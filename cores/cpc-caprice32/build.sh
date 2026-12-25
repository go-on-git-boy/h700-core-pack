#!/bin/bash
# Builds cap32_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/cpc-caprice32
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/libretro-cap32 "$SRC"
git -C "$SRC" checkout -q -f 53ad3c3757fb8a7db1e77188248414be21ae20a0
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/cpc-caprice32/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/cpc-caprice32.log" 2>&1 || { grep -m5 -A5 error "$WORK/cpc-caprice32.log"; exit 1; }
finish "$SRC/cap32_libretro.so" "$HOME_/out/cap32_libretro.so"
