#!/bin/bash
# Builds gambatte_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/gb-gambatte
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/gambatte-libretro "$SRC"
git -C "$SRC" checkout -q -f c0d68b5558324305da54bd5d1a31af66c4b0bf5a
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/gb-gambatte/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/gb-gambatte.log" 2>&1 || { grep -m5 -A5 error "$WORK/gb-gambatte.log"; exit 1; }
finish "$SRC/gambatte_libretro.so" "$HOME_/out/gambatte_libretro.so"
