#!/bin/bash
# Builds gw_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/game-and-watch-gw
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/gw-libretro "$SRC"
git -C "$SRC" checkout -q -f 864cffd1a73acfecc79c9e9daec9f45d71b44efd
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/game-and-watch-gw.log" 2>&1 || { grep -m5 -A5 error "$WORK/game-and-watch-gw.log"; exit 1; }
finish "$SRC/gw_libretro.so" "$HOME_/out/gw_libretro.so"
