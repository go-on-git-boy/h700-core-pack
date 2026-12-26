#!/bin/bash
# Builds jaxe_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/chip8-jaxe
[ -d "$SRC/.git" ] || git clone -q https://github.com/kurtjd/jaxe "$SRC"
git -C "$SRC" checkout -q -f c767afd785e01a15bcd575a2d93b737add82b675
git -C "$SRC" clean -q -fdx
git -C "$SRC" submodule update -q --init --recursive
git -C "$SRC" submodule foreach -q --recursive "git clean -q -fdx"
cd "$SRC"
make -f Makefile.libretro -j"$(nproc)" platform=unix CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" > "$WORK/chip8-jaxe.log" 2>&1 || { grep -m5 -A5 error "$WORK/chip8-jaxe.log"; exit 1; }
finish "$SRC/jaxe_libretro.so" "$HOME_/out/jaxe_libretro.so"
