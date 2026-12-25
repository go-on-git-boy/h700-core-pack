#!/bin/bash
# Builds cubspielecom_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/game-com-cubspielecom
[ -d "$SRC/.git" ] || git clone -q https://github.com/ONLYUSEmeFEET/cubspielecom-libretro "$SRC"
git -C "$SRC" checkout -q -f ea2af5b1506df4ffd1fdbb64c74fe70e7fb7b7db
git -C "$SRC" clean -q -fdx
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/game-com-cubspielecom.log" 2>&1 || { grep -m5 -A5 error "$WORK/game-com-cubspielecom.log"; exit 1; }
finish "$SRC/cubspielecom_libretro.so" "$HOME_/out/cubspielecom_libretro.so"
