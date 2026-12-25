#!/bin/bash
# Builds fuse_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/spectrum-fuse
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/fuse-libretro "$SRC"
git -C "$SRC" checkout -q -f 17dc5532aa29448a764a922a1b99f57d5e308dde
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/spectrum-fuse.log" 2>&1 || { grep -m5 -A5 error "$WORK/spectrum-fuse.log"; exit 1; }
finish "$SRC/fuse_libretro.so" "$HOME_/out/fuse_libretro.so"
