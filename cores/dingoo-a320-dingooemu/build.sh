#!/bin/bash
# Builds dingooemu_libretro.so for the H700. Needs git, python3-venv and rustup (https://rustup.rs).
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/dingoo-a320-dingooemu
fetch "$SRC" https://github.com/AloysHF/DingooEmu c0b994fa64c53bf66cc0beffe3dc1cbcbc25602f "$PWD/cores/dingoo-a320-dingooemu/h700.patch"
RUST=1.97.0
rustup toolchain install $RUST --profile minimal --target aarch64-unknown-linux-gnu > "$WORK/dingoo-a320-dingooemu.log" 2>&1
C=${CARGO_HOME:-$HOME/.cargo}; R=${RUSTUP_HOME:-$HOME/.rustup}
export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=$TC/cc
export RUSTFLAGS="--remap-path-prefix=$SRC=. --remap-path-prefix=$C/registry/src=crates --remap-path-prefix=$R=rust"
(cd "$SRC" && cargo +$RUST build --release --locked --target aarch64-unknown-linux-gnu) >> "$WORK/dingoo-a320-dingooemu.log" 2>&1 || { grep -m5 -A9 "^error" "$WORK/dingoo-a320-dingooemu.log"; exit 1; }
finish "$SRC/target/aarch64-unknown-linux-gnu/release/libdingooemu.so" "$PWD/out/dingooemu_libretro.so"
