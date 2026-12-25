#!/bin/bash
# Builds vitaquake2_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/quake2-vitaquake2
fetch "$SRC" https://github.com/libretro/vitaquake2 dcacaf52c22f5bc669dad457f038152fdf277953 "$PWD/cores/quake2-vitaquake2/h700.patch"
export SOURCE_DATE_EPOCH=1798000000 # the date in the version text, so that every build gives the same file
# profile.txt tells the compiler which lines run most. It changes no result.
F="-gline-tables-only -fdebug-info-for-profiling -fprofile-sample-use=$PWD/cores/quake2-vitaquake2/profile.txt -ffile-prefix-map=$SRC=."
for c in cc c++; do printf '#!/bin/bash\nexec "%s" "$@" %s\n' "$TC/plain-$c" "$F" > "$SRC/.$c"; chmod +x "$SRC/.$c"; done
# SMALL_SCREEN: the picture size starts at 320 x 240
make -C "$SRC" -j"$(nproc)" platform=unix SMALL_SCREEN=1 CC="$SRC/.cc" CXX="$SRC/.c++" LD="$SRC/.c++" > "$WORK/quake2-vitaquake2.log" 2>&1 || { grep -m5 -A5 error "$WORK/quake2-vitaquake2.log"; exit 1; }
finish "$SRC/vitaquake2_libretro.so" "$PWD/out/vitaquake2_libretro.so"
