#!/bin/bash
# Builds yabasanshiro_libretro.so for the H700. Needs git, make, gcc, python3-venv, binutils and the OpenGL ES headers.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/saturn-yabasanshiro
fetch "$SRC" https://github.com/libretro/yabause 848ad362e946dee15ff6f9fa66a61366913eda8e "$PWD/cores/saturn-yabasanshiro/h700.patch"
gl_standins
OUT=$PWD/out
cd "$SRC/yabause/src/libretro"
make -j"$(nproc)" platform=arm64_cortex_a53_gles3 CC="$TC/plain-cc -ffile-prefix-map=$SRC=." CXX="$TC/plain-c++ -ffile-prefix-map=$SRC=." AR="$TC/ar" HOST_CC=gcc \
	LDFLAGS="-lpthread -fPIC -shared -Wl,--version-script=link.T -L$WORK/gl" > "$WORK/saturn-yabasanshiro.log" 2>&1 || { grep -m5 -A5 error "$WORK/saturn-yabasanshiro.log"; exit 1; }
finish "$SRC/yabause/src/libretro/yabasanshiro_libretro.so" "$OUT/yabasanshiro_libretro.so"
