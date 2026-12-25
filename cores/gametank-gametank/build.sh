#!/bin/bash
# Builds gametank_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/gametank-gametank
[ -d "$SRC/.git" ] || git clone -q https://github.com/SundownerSport/gametank-libretro "$SRC"
git -C "$SRC" checkout -q -f b9d0436ba70786912e9ef2dda9b3b3ee8e1c3c13
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/gametank-gametank.log" 2>&1 || { grep -m5 -A5 error "$WORK/gametank-gametank.log"; exit 1; }
finish "$SRC/gametank_libretro.so" "$HOME_/out/gametank_libretro.so"
