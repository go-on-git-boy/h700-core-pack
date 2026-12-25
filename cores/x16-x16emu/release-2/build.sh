#!/bin/bash
# Builds x16emu_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../../.."
. scripts/toolchain.sh
SRC=$WORK/x16-release-2
fetch "$SRC" https://github.com/WizzardSK/x16emu-libretro 9b492982f078cf3a16583380b485616e953d3ca6 "$PWD/cores/x16-x16emu/release-2/h700.patch"
make -C "$SRC" -j"$(nproc)" platform=unix CC="$TC/plain-cc" CXX="$TC/plain-c++" -f Makefile.libretro HAVE_ZLIB=0 CFLAGS="-flto -O3" CXXFLAGS="-flto -O3" LDFLAGS="-flto" > "$WORK/x16-release-2.log" 2>&1 || { grep -m5 -A5 error "$WORK/x16-release-2.log"; exit 1; }
finish "$SRC/x16emu_libretro.so" "$PWD/out/x16-release-2/x16emu_libretro.so"
