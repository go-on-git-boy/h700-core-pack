#!/bin/bash
# Builds fbneo_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/arcade-fbneo
# Only this one version, the whole history is very big
[ -d "$SRC/.git" ] || { git init -q "$SRC"; git -C "$SRC" fetch -q --depth 1 https://github.com/libretro/FBNeo 6a5cc250c2db8d874a06ee86e302a2a78918b4c1; }
git -C "$SRC" checkout -q -f 6a5cc250c2db8d874a06ee86e302a2a78918b4c1
git -C "$SRC" clean -q -fdx
git -C "$SRC" apply "$HOME_/cores/arcade-fbneo/h700.patch"
cd "$SRC/src/burner/libretro"
make -f Makefile -j"$(nproc)" platform=h700 USE_CYCLONE=0 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/arcade-fbneo.log" 2>&1 || { grep -m5 -A5 error "$WORK/arcade-fbneo.log"; exit 1; }
finish "$SRC/src/burner/libretro/fbneo_libretro.so" "$HOME_/out/fbneo_libretro.so"
