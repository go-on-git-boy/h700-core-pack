#!/bin/bash
# Builds dosbox_pure_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/dos-dosbox-pure
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/dosbox-pure "$SRC"
git -C "$SRC" checkout -q -f e39497e7c2a32c67c26e6598dd14f6d58c384bfd
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix STRIPCMD=true CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/dos-dosbox-pure.log" 2>&1 || { grep -m5 -A5 error "$WORK/dos-dosbox-pure.log"; exit 1; }
finish "$SRC/dosbox_pure_libretro.so" "$HOME_/out/dosbox_pure_libretro.so"
