#!/bin/bash
# Builds vice_x128_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/c128-vice-x128
fetch "$SRC" https://github.com/libretro/vice-libretro cd72607de795d70fee50b77b8ada053c7847ef55 "$PWD/cores/c128-vice-x128/h700.patch"
# The core has its build time inside
export SOURCE_DATE_EPOCH=1766600000 LC_ALL=C
make -C "$SRC" -j"$(nproc)" platform=unix EMUTYPE=x128 OBJDIR=obj_x128 CC="$TC/plain-cc" CXX="$TC/plain-c++" AR="$TC/ar" > "$WORK/c128-vice-x128.log" 2>&1 || { grep -m5 -A5 error "$WORK/c128-vice-x128.log"; exit 1; }
(cd "$SRC" && "$TC/c++" -shared -Wl,--version-script=libretro/link.T -Wl,--gc-sections -o vice_x128_h700.so $(find obj_x128 -name "*.o" | sort) -lm -lpthread)
finish "$SRC/vice_x128_h700.so" "$PWD/out/vice_x128_libretro.so"
