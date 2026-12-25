#!/bin/bash
# Builds puae2021_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/amiga-puae2021
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/libretro-uae "$SRC"
git -C "$SRC" checkout -q -f 7cb57adb4b83f7d00c02c34f84a400afd4d0613e
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/amiga-puae2021/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/amiga-puae2021.log" 2>&1 || { grep -m5 -A5 error "$WORK/amiga-puae2021.log"; exit 1; }
finish "$SRC/puae2021_libretro.so" "$HOME_/out/puae2021_libretro.so"
