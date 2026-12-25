#!/bin/bash
# Builds stella2014_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/atari2600-stella2014
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/stella2014-libretro "$SRC"
git -C "$SRC" checkout -q -f 7d1361e407e63f29e52892655069e5fb4096e691
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/atari2600-stella2014/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/atari2600-stella2014.log" 2>&1 || { grep -m5 -A5 error "$WORK/atari2600-stella2014.log"; exit 1; }
finish "$SRC/stella2014_libretro.so" "$HOME_/out/stella2014_libretro.so"
