#!/bin/bash
# Builds theodore_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/thomson-theodore
[ -d "$SRC/.git" ] || git clone -q https://github.com/Zlika/theodore "$SRC"
git -C "$SRC" checkout -q -f 83d1fab9b7443aaabb2fd62daafa056d81b6327b
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/thomson-theodore.log" 2>&1 || { grep -m5 -A5 error "$WORK/thomson-theodore.log"; exit 1; }
finish "$SRC/theodore_libretro.so" "$HOME_/out/theodore_libretro.so"
