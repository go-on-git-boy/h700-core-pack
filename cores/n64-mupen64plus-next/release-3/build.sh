#!/bin/bash
# Builds mupen64plus_next_libretro.so for the H700. Needs git, make and python3-venv, and the OpenGL ES headers.
cd "$(dirname "$0")/../../.."
. scripts/toolchain.sh
SRC=$WORK/n64-release-3
fetch "$SRC" https://github.com/libretro/mupen64plus-libretro-nx 8623e490a8773fcb6c10f424cebbdb0ac44e88ea "$PWD/cores/n64-mupen64plus-next/release-3/h700.patch"
gl_standins
make -C "$SRC" -j"$(nproc)" platform=arm64_cortex_a53_gles3 CC="$TC/plain-cc" CXX="$TC/plain-c++" ARCH=aarch64 PIC=1 CC_AS="$TC/plain-cc" AR="$TC/ar" "GL_LIB=-L$WORK/gl -lGLESv2 -lEGL $TC/dso.o" > "$WORK/n64-release-3.log" 2>&1 || { grep -m5 -A5 error "$WORK/n64-release-3.log"; exit 1; }
GL_LINKED=1 finish "$SRC/mupen64plus_next_libretro.so" "$PWD/out/n64-release-3/mupen64plus_next_libretro.so"
