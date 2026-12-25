#!/bin/bash
# Builds picodrive_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/sega-picodrive
[ -d "$SRC/.git" ] || git clone -q https://github.com/irixxxx/picodrive "$SRC"
git -C "$SRC" checkout -q -f b0be121b7d58d6ee1ee2809974e62893c80a8264
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
git -C "$SRC" apply "$HOME_/cores/sega-picodrive/h700.patch"
cd "$SRC"
sed -i 's/-Wl,--gc-sections//' Makefile.libretro
make -f Makefile.libretro -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/sega-picodrive.log" 2>&1 || { grep -m5 -A5 error "$WORK/sega-picodrive.log"; exit 1; }
finish "$SRC/picodrive_libretro.so" "$HOME_/out/picodrive_libretro.so"
