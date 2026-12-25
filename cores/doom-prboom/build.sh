#!/bin/bash
# Builds prboom_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/doom-prboom
fetch "$SRC" https://github.com/libretro/libretro-prboom c444e6ece5c3855d31f1f9b86a2ce37908bb0ecd "$PWD/cores/doom-prboom/h700.patch"
# profile.txt tells the compiler which lines run most. It changes no result.
F="-fvisibility=hidden -flto -gline-tables-only -fdebug-info-for-profiling -fprofile-sample-use=$PWD/cores/doom-prboom/profile.txt -ffile-prefix-map=$SRC=."
for c in cc c++; do printf '#!/bin/bash\nexec "%s" "$@" %s\n' "$TC/plain-$c" "$F" > "$SRC/.$c"; chmod +x "$SRC/.$c"; done
# HAVE_HW: the renderers for graphics chips are left out, this core draws with the processor
make -C "$SRC" -j"$(nproc)" platform=unix HAVE_HW_RENDER=0 HAVE_HW_GL=0 HAVE_HW_VULKAN=0 CC="$SRC/.cc" CXX="$SRC/.c++" AR="$TC/ar" > "$WORK/doom-prboom.log" 2>&1 || { grep -m5 -A5 error "$WORK/doom-prboom.log"; exit 1; }
finish "$SRC/prboom_libretro.so" "$PWD/out/prboom_libretro.so"
