#!/bin/bash
# Builds freechaf_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/channelf-freechaf
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/FreeChaF "$SRC"
git -C "$SRC" checkout -q -f 76c7a84f1f7e80f3e6f2bba96fe100cb24e99124
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/channelf-freechaf.log" 2>&1 || { grep -m5 -A5 error "$WORK/channelf-freechaf.log"; exit 1; }
finish "$SRC/freechaf_libretro.so" "$HOME_/out/freechaf_libretro.so"
