#!/bin/bash
# Builds opera_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/3do-opera
fetch "$SRC" https://github.com/libretro/opera-libretro ad9d717a44076282f059830ddf52f716bbd844d2 "$PWD/cores/3do-opera/h700.patch"
# profile.txt tells the compiler which lines run most. It changes no result.
F="-gline-tables-only -fdebug-info-for-profiling -fprofile-sample-use=$PWD/cores/3do-opera/profile.txt -ffile-prefix-map=$SRC=."
for c in cc c++; do printf '#!/bin/bash\nexec "%s" "$@" %s\n' "$TC/plain-$c" "$F" > "$SRC/.$c"; chmod +x "$SRC/.$c"; done
make -C "$SRC" -j"$(nproc)" platform=unix CC="$SRC/.cc" CXX="$SRC/.c++" OPT=-O2 > "$WORK/3do-opera.log" 2>&1 || { grep -m5 -A5 error "$WORK/3do-opera.log"; exit 1; }
finish "$SRC/opera_libretro.so" "$PWD/out/opera_libretro.so"
