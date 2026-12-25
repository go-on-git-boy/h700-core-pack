#!/bin/bash
# Builds amiarcadia_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/arcadia2001-amiarcadia
[ -d "$SRC/.git" ] || git clone -q https://github.com/warmenhoven/amiarcadia "$SRC"
git -C "$SRC" checkout -q -f 8ca27c925833fe0021475155512c7f467924f647
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/arcadia2001-amiarcadia.log" 2>&1 || { grep -m5 -A5 error "$WORK/arcadia2001-amiarcadia.log"; exit 1; }
finish "$SRC/amiarcadia_libretro.so" "$HOME_/out/amiarcadia_libretro.so"
