#!/bin/bash
# Builds reminiscence_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/flashback-reminiscence
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/REminiscence "$SRC"
git -C "$SRC" checkout -q -f e6c0b0039258004f8bc377ddb88c0e931db131ce
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/flashback-reminiscence.log" 2>&1 || { grep -m5 -A5 error "$WORK/flashback-reminiscence.log"; exit 1; }
finish "$SRC/reminiscence_libretro.so" "$HOME_/out/reminiscence_libretro.so"
