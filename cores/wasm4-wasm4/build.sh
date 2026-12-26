#!/bin/bash
# Builds wasm4_libretro.so for the H700. Needs git, make, cmake and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/wasm4-wasm4
V=runtimes/native/vendor
# not fetch from toolchain.sh: the patch changes the submodule wasm3
[ -d "$SRC/.git" ] || git clone -q https://github.com/aduros/wasm4 "$SRC"
git -C "$SRC" checkout -q -f a79314df03c7c859239f81a3958152c09c3aeaf9
git -C "$SRC" submodule -q update --init --force $V/wasm3 $V/toywasm
git -C "$SRC" clean -q -fdx
git -C "$SRC/$V/wasm3" clean -q -fdx
git -C "$SRC/$V/wasm3" apply "$HOME_/cores/wasm4-wasm4/h700.patch"
{ cmake -S "$SRC/runtimes/native" -B "$SRC/build" -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE="$TC/plain.cmake" -DLIBRETRO=ON -DWASM_BACKEND=wasm3 -DCMAKE_SHARED_LINKER_FLAGS=-lm "-DCMAKE_C_FLAGS=-ffile-prefix-map=$SRC=." &&
cmake --build "$SRC/build" -j"$(nproc)" --target wasm4_libretro; } > "$WORK/wasm4-wasm4.log" 2>&1 || { grep -m5 -A5 -i error "$WORK/wasm4-wasm4.log"; exit 1; }
finish "$SRC/build/wasm4_libretro.so" "$HOME_/out/wasm4_libretro.so"
