#!/bin/bash
# Builds race_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/neo-geo-pocket-race
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/RACE "$SRC"
git -C "$SRC" checkout -q -f c660d9ab5aafb47aefff90182ca90d319ad9b077
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/neo-geo-pocket-race/h700.patch"
cd "$SRC"
make -f Makefile -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/neo-geo-pocket-race.log" 2>&1 || { grep -m5 -A5 error "$WORK/neo-geo-pocket-race.log"; exit 1; }
finish "$SRC/race_libretro.so" "$HOME_/out/race_libretro.so"
