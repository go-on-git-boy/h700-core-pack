#!/bin/bash
# Builds scummvm_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/scummvm-scummvm
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/scummvm "$SRC"
git -C "$SRC" checkout -q -f 9ca99835452ed8a1c2ef22d6e30a4795e5417877
git -C "$SRC" clean -q -fdx
cd "$SRC/backends/platform/libretro"
make -f Makefile -j"$(nproc)" platform=unix RANLIB="$TC/ranlib" CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar cru" > "$WORK/scummvm-scummvm.log" 2>&1 || { grep -m5 -A5 error "$WORK/scummvm-scummvm.log"; exit 1; }
finish "$SRC/backends/platform/libretro/scummvm_libretro.so" "$HOME_/out/scummvm_libretro.so"
