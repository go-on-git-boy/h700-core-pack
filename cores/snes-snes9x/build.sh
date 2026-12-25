#!/bin/bash
# Builds snes9x_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/snes-snes9x
fetch "$SRC" https://github.com/libretro/snes9x af870e0e46e02c64818d02db221040cc06d4aafc "$PWD/cores/snes-snes9x/h700.patch"
F="-fvisibility=hidden -flto -ffile-prefix-map=$SRC=."
for c in cc c++; do printf '#!/bin/bash\nexec "%s" "$@" %s\n' "$TC/plain-$c" "$F" > "$SRC/.$c"; chmod +x "$SRC/.$c"; done
make -C "$SRC/libretro" -j"$(nproc)" platform=unix CC="$SRC/.cc" CXX="$SRC/.c++" AR="$TC/ar" > "$WORK/snes-snes9x.log" 2>&1 || { grep -m5 -A5 error "$WORK/snes-snes9x.log"; exit 1; }
finish "$SRC/libretro/snes9x_libretro.so" "$PWD/out/snes9x_libretro.so"
