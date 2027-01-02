#!/bin/sh
# Deep guest profile of PurMark PART scenes. Host timings are not performance.
# Usage: test/emu/matrix/run_profile.sh [OUTDIR]
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
OUT=${1:-/tmp/pngc-emu-profile}
mkdir -p "$OUT"
FRAMES=${PNGC_PROFILE_FRAMES:-900}
ARCH=${PNGC_MATRIX_ARCH:-native}
if [ "$ARCH" = aarch64 ]; then
  TIMEOUT=${PNGC_EMU_TIMEOUT:-1200}
else
  TIMEOUT=${PNGC_EMU_TIMEOUT:-240}
fi
CORE=${PNGC_MATRIX_CORE:-}
HOST="$OUT/pngc_emu_host"
PARTDIR=${PNGC_PART_DIR:-/tmp/pngc-part}

if [ "$ARCH" = aarch64 ]; then
  CORE=${CORE:-/tmp/pngc-gles-out/dolphin_libretro.so}
  aarch64-linux-gnu-gcc -O2 "$ROOT/test/emu/pngc_emu_host.c" -ldl -o "$HOST"
  SYSROOT=${PNGC_AARCH64_SYSROOT:-/tmp/aarch64-sysroot}
  export __EGL_VENDOR_LIBRARY_DIRS="$SYSROOT/usr/share/glvnd/egl_vendor.d"
  export LIBGL_DRIVERS_PATH="$SYSROOT/usr/lib/aarch64-linux-gnu/dri"
  export LIBGL_ALWAYS_SOFTWARE=1
  export LD_LIBRARY_PATH="$SYSROOT/usr/lib/aarch64-linux-gnu:$SYSROOT/lib/aarch64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
else
  CORE=${CORE:-/tmp/pngc-x86-out/dolphin_libretro.so}
  cc -O2 "$ROOT/test/emu/pngc_emu_host.c" -ldl -o "$HOST"
  export LIBGL_ALWAYS_SOFTWARE=1
fi

for part in 0 1 2 3; do
  dol="$PARTDIR/part${part}.dol"
  dir="$OUT/part${part}"
  rm -rf "$dir"
  mkdir -p "$dir"
  printf 'dolphin_gfx_backend=gles\ndolphin_bench=deep\n' > "$dir/pngc-override.cfg"
  export PNGC_ALLOW_SOFTWARE_GPU=1
  export PNGC_BENCH=deep
  export PNGC_BENCH_OUT="$dir/pngc-bench.json"
  export PNGC_OPT_OUT="$dir/pngc-opt.json"
  export PNGC_EMU_BACKEND=gles
  export PNGC_EMU_TIMEOUT="$TIMEOUT"
  (
    cd "$dir"
    if [ "$ARCH" = aarch64 ]; then
      qemu-aarch64-static -L "${PNGC_AARCH64_SYSROOT:-/tmp/aarch64-sysroot}" \
        "$HOST" "$CORE" "$dol" "$dir" "$FRAMES" "$dir"
    else
      "$HOST" "$CORE" "$dol" "$dir" "$FRAMES" "$dir"
    fi
  ) > "$dir/host.txt" 2> "$dir/host.err" || true
  echo "part${part} frames $(wc -l < "$dir/frame-hashes.txt" 2>/dev/null || echo 0)"
done
