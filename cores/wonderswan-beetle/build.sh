#!/bin/bash
# Builds mednafen_wswan_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/wonderswan-beetle
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/beetle-wswan-libretro "$SRC"
git -C "$SRC" checkout -q -f 4b01295838ea89e3f1355bbe4cb5cf98aa6108cd
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/wonderswan-beetle.log" 2>&1 || { grep -m5 -A5 error "$WORK/wonderswan-beetle.log"; exit 1; }
finish "$SRC/mednafen_wswan_libretro.so" "$HOME_/out/mednafen_wswan_libretro.so"
