#!/bin/bash
# Builds playdiaemu_libretro.so for the H700. Needs git, python3-venv and rustup (https://rustup.rs).
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
HOME_=$PWD
SRC=$WORK/playdia-playdiaemu
[ -d "$SRC/.git" ] || git clone -q https://github.com/AloysHF/PlaydiaEmu "$SRC"
git -C "$SRC" checkout -q -f 17d3b09522533651bb0b812ce05065b639083914
git -C "$SRC" clean -q -fdx
RUST=1.97.0
rustup toolchain install $RUST --profile minimal --target aarch64-unknown-linux-gnu > "$WORK/playdia-playdiaemu.log" 2>&1
C=${CARGO_HOME:-$HOME/.cargo}; R=${RUSTUP_HOME:-$HOME/.rustup}
export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=$TC/cc
export RUSTFLAGS="--remap-path-prefix=$SRC=. --remap-path-prefix=$C/registry/src=crates --remap-path-prefix=$R=rust"
(cd "$SRC" && cargo +$RUST build --release --locked -p playdiaemu-libretro --target aarch64-unknown-linux-gnu) >> "$WORK/playdia-playdiaemu.log" 2>&1 || { grep -m5 -A9 "^error" "$WORK/playdia-playdiaemu.log"; exit 1; }
F=$(ls "$SRC"/target/aarch64-unknown-linux-gnu/release/libplaydiaemu*.so | head -1)
finish "$F" "$HOME_/out/playdiaemu_libretro.so"
