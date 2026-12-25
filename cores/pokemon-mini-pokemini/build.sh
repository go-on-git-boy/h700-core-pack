#!/bin/bash
# Builds pokemini_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/pokemon-mini-pokemini
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/PokeMini "$SRC"
git -C "$SRC" checkout -q -f 78656d4615691c393e65e48672ce5fff5b1f97d3
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/pokemon-mini-pokemini/h700.patch"
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=h700 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/pokemon-mini-pokemini.log" 2>&1 || { grep -m5 -A5 error "$WORK/pokemon-mini-pokemini.log"; exit 1; }
finish "$SRC/pokemini_libretro.so" "$HOME_/out/pokemini_libretro.so"
