#!/bin/bash
# Builds mednafen_pce_fast_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/turbografx-16-beetle-pce-fast
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/beetle-pce-fast-libretro "$SRC"
git -C "$SRC" checkout -q -f 2e08e70fdb558ad865b738d48ffab5b03c4716e7
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/turbografx-16-beetle-pce-fast/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/turbografx-16-beetle-pce-fast.log" 2>&1 || { grep -m5 -A5 error "$WORK/turbografx-16-beetle-pce-fast.log"; exit 1; }
finish "$SRC/mednafen_pce_fast_libretro.so" "$HOME_/out/mednafen_pce_fast_libretro.so"
