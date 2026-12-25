#!/bin/bash
# Builds np2kai_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/pc98-np2kai
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/NP2kai "$SRC"
git -C "$SRC" checkout -q -f 1f9d90c521670ad9dc1df170786f0b854eab8815
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC/sdl"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/pc98-np2kai.log" 2>&1 || { grep -m5 -A5 error "$WORK/pc98-np2kai.log"; exit 1; }
finish "$SRC/sdl/np2kai_libretro.so" "$HOME_/out/np2kai_libretro.so"
