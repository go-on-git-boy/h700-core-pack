#!/bin/bash
# Builds minivmac_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/macintosh-minivmac
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/libretro-minivmac "$SRC"
git -C "$SRC" checkout -q -f babdf7b53d361a7225858b68a8a64efe8b06f5e5
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/macintosh-minivmac.log" 2>&1 || { grep -m5 -A5 error "$WORK/macintosh-minivmac.log"; exit 1; }
finish "$SRC/minivmac_libretro.so" "$HOME_/out/minivmac_libretro.so"
