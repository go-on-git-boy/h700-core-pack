#!/bin/bash
# Builds mgba_libretro.so for the H700. Needs git, cmake, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/gba-mgba
fetch "$SRC" https://github.com/libretro/mgba 0756cfb071bf1031b60777cfa02efa360a015c32 "$PWD/cores/gba-mgba/h700.patch"
git -C "$SRC" apply "$PWD/cores/gba-mgba/h700-extras.patch"
git -C "$SRC" apply "$PWD/cores/gba-mgba/h700-pictures-under.patch"
# profile.txt tells the compiler which lines run most. It changes no result.
F="-fvisibility=hidden -flto -gline-tables-only -fdebug-info-for-profiling -fprofile-sample-use=$PWD/cores/gba-mgba/profile.txt -ffile-prefix-map=$SRC=."
{ cmake -S "$SRC" -B "$SRC/b" -G "Unix Makefiles" -DCMAKE_TOOLCHAIN_FILE="$TC/plain.cmake" -DLIBMGBA_ONLY=ON -DBUILD_LIBRETRO=ON -DCMAKE_BUILD_TYPE=Release -DBUILD_LTO=OFF -DCMAKE_C_FLAGS="$F" &&
make -C "$SRC/b" -j"$(nproc)" mgba_libretro; } > "$WORK/gba-mgba.log" 2>&1 || { grep -m5 -A5 error "$WORK/gba-mgba.log"; exit 1; }
finish "$SRC/b/mgba_libretro.so" "$PWD/out/mgba_libretro.so"
