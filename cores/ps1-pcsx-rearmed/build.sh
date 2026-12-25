#!/bin/bash
# Builds pcsx_rearmed_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/ps1-pcsx-rearmed
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/pcsx_rearmed "$SRC"
git -C "$SRC" checkout -q -f e18c57469424764a191275868fa292da5899cb42
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/ps1-pcsx-rearmed.log" 2>&1 || { grep -m5 -A5 error "$WORK/ps1-pcsx-rearmed.log"; exit 1; }
finish "$SRC/pcsx_rearmed_libretro.so" "$HOME_/out/pcsx_rearmed_libretro.so"
