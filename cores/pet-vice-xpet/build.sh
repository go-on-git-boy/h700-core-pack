#!/bin/bash
# Builds vice_xpet_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/pet-vice-xpet
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/vice-libretro "$SRC"
git -C "$SRC" checkout -q -f cd72607de795d70fee50b77b8ada053c7847ef55
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/pet-vice-xpet/h700.patch"
cd "$SRC"
# The core has its build time inside
export SOURCE_DATE_EPOCH=1766600000 LC_ALL=C
make -f Makefile -j"$(nproc)" platform=h700 EMUTYPE=xpet CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/pet-vice-xpet.log" 2>&1 || { grep -m5 -A5 error "$WORK/pet-vice-xpet.log"; exit 1; }
finish "$SRC/vice_xpet_libretro.so" "$HOME_/out/vice_xpet_libretro.so"
