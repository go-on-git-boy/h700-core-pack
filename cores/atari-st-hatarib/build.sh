#!/bin/bash
# Builds hatarib_libretro.so for the H700. Needs git, make, cmake and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/atari-st-hatarib
[ -d "$SRC/.git" ] || git clone -q https://github.com/bbbradsmith/hatariB "$SRC"
git -C "$SRC" checkout -q -f 793b4e009125c2549a27b6c63ef43d0d929b6494
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f makefile.zlib PWD="$PWD" CC="$TC/plain-cc" AR="$TC/ar" RANLIB="$TC/ranlib" > "$WORK/atari-st-hatarib.log" 2>&1
make core COREFILE=hatarib_libretro CC="$TC/plain-cc -ffile-prefix-map=$SRC=." AR="$TC/ar" CMAKEFLAGS_EXTRA="-DCMAKE_TOOLCHAIN_FILE=$TC/plain.cmake -DCMAKE_BUILD_TYPE=Release" >> "$WORK/atari-st-hatarib.log" 2>&1 || { grep -m5 -A5 error "$WORK/atari-st-hatarib.log"; exit 1; }
finish "$(find build -name hatarib_libretro.so | head -1)" "$HOME_/out/hatarib_libretro.so"
