#!/bin/bash
# Builds virtualjaguar_libretro.so, release 2, for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../../.."
. scripts/toolchain.sh
SRC=$WORK/jaguar-release-2
fetch "$SRC" https://github.com/libretro/virtualjaguar-libretro 972d654ee509c249c094a485f9297b2a05c94bd7 "$PWD/cores/jaguar-virtualjaguar/release-2/h700.patch"
# profile.txt tells the compiler which lines run most. It changes no result.
F="-gline-tables-only -fdebug-info-for-profiling -fprofile-sample-use=$PWD/cores/jaguar-virtualjaguar/release-2/profile.txt -ffile-prefix-map=$SRC=."
for c in cc c++; do printf '#!/bin/bash\nexec "%s" "$@" %s\n' "$TC/plain-$c" "$F" > "$SRC/.$c"; chmod +x "$SRC/.$c"; done
make -C "$SRC" -j"$(nproc)" platform=unix CC="$SRC/.cc" CXX="$SRC/.c++" LD="$SRC/.cc" ARCH=aarch64 > "$WORK/jaguar-release-2.log" 2>&1 || { grep -m5 -A5 error "$WORK/jaguar-release-2.log"; exit 1; }
finish "$SRC/virtualjaguar_libretro.so" "$PWD/out/jaguar-release-2/virtualjaguar_libretro.so"
