#!/bin/bash
# Builds neocd_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/neo-geo-cd-neocd
fetch "$SRC" https://github.com/libretro/neocd_libretro b1e04c738cb48a1dae0574b8877f6a116d270ca1 "$PWD/cores/neo-geo-cd-neocd/h700.patch"
F="-fvisibility=hidden -flto -ffile-prefix-map=$SRC=."
for c in cc c++; do printf '#!/bin/bash\nexec "%s" "$@" %s\n' "$TC/plain-$c" "$F" > "$SRC/.$c"; chmod +x "$SRC/.$c"; done
make -C "$SRC" -j"$(nproc)" platform=unix CC="$SRC/.cc" CXX="$SRC/.c++" AR="$TC/ar" > "$WORK/neo-geo-cd-neocd.log" 2>&1 || { grep -m5 -A5 error "$WORK/neo-geo-cd-neocd.log"; exit 1; }
finish "$SRC/neocd_libretro.so" "$PWD/out/neocd_libretro.so"
