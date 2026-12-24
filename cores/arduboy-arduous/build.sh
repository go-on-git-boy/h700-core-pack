#!/bin/bash
# Builds arduous_libretro.so for the H700. Needs git, make and python3-venv and cmake.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/arduboy-arduous
# The patch also changes the submodule simavr, so the submodule has to be there before it
[ -d "$SRC/.git" ] || git clone -q https://github.com/libretro/arduous "$SRC"
git -C "$SRC" checkout -q -f 831b83e67ad46e8c86b8165649ff81bc6fc6c157
git -C "$SRC" submodule update -q --init --force
git -C "$SRC" clean -q -ffdx; git -C "$SRC" submodule foreach -q git clean -q -ffdx
git -C "$SRC" apply --exclude=simavr "$PWD/cores/arduboy-arduous/h700.patch"
cmake -S "$SRC" -B "$WORK/arduboy-arduous-build" -DCMAKE_TOOLCHAIN_FILE="$TC/plain.cmake" -DCMAKE_BUILD_TYPE=Release -DWERROR=OFF -DLIBRETRO=ON -DLIBRETRO_STATIC=0 -DCMAKE_POLICY_VERSION_MINIMUM=3.5 > "$WORK/arduboy-arduous-cmake.log" 2>&1 || { tail -20 "$WORK/arduboy-arduous-cmake.log"; exit 1; }
make -C "$WORK/arduboy-arduous-build" -j"$(nproc)"  > "$WORK/arduboy-arduous.log" 2>&1 || { grep -m5 -A5 error "$WORK/arduboy-arduous.log"; exit 1; }
finish "$(find "$WORK/arduboy-arduous-build" -name arduous_libretro.so | head -1)" "$PWD/out/arduous_libretro.so"
