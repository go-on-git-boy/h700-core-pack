#!/bin/bash
# Builds uw8_libretro.so for the H700. Needs git, make and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/microw8-uw8
# not fetch from toolchain.sh: the patch changes the submodule wasm3
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/uw8-libretro "$SRC"
git -C "$SRC" checkout -q -f 1a64f4bde9662cb3dc04214d2b9f8ead19c85f0a
git -C "$SRC" submodule -q update --init --force
git -C "$SRC" clean -q -fdx
git -C "$SRC/wasm3" clean -q -fdx
git -C "$SRC/wasm3" apply -p2 "$PWD/cores/microw8-uw8/h700.patch"
make -C "$SRC" -j"$(nproc)" platform=unix SHARED=-shared CC="$TC/plain-cc" > "$WORK/microw8-uw8.log" 2>&1 || { grep -m5 -A5 error "$WORK/microw8-uw8.log"; exit 1; }
finish "$SRC/uw8_libretro.so" "$PWD/out/uw8_libretro.so"
