#!/bin/bash
# Builds mednafen_pcfx_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../../.."
. scripts/toolchain.sh
SRC=$WORK/pcfx-release-2
fetch "$SRC" https://github.com/libretro/beetle-pcfx-libretro c1650bad5fbdcc3c3ccd45e29e3983e1ccf16cff "$PWD/cores/pcfx-beetle/release-2/h700.patch"
make -C "$SRC" -j"$(nproc)" platform=unix CC="$TC/plain-cc" CXX="$TC/plain-c++" IS_X86=0 > "$WORK/pcfx-release-2.log" 2>&1 || { grep -m5 -A5 error "$WORK/pcfx-release-2.log"; exit 1; }
finish "$SRC/mednafen_pcfx_libretro.so" "$PWD/out/pcfx-release-2/mednafen_pcfx_libretro.so"
