#!/bin/sh
# Emulator correctness matrix. Timings are ignored. Not a device result.
# Native x86_64 validates GX/FIFO/graphics/option plumbing and SAME RUN CHECK.
# ARM64 JIT paths (reorder, translate loops, fast float, fast routines) need the
# aarch64 core. Set PNGC_MATRIX_ARCH=aarch64 to run those under qemu.
#
# Usage: test/emu/matrix/run_matrix.sh [OUTDIR]
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
OUT=${1:-/tmp/pngc-emu-matrix}
mkdir -p "$OUT"
DOL=${PNGC_DOL:-"/tmp/purmark-dol/GameCube Benchmark.dol"}
FRAMES=${PNGC_MATRIX_FRAMES:-4000}
ARCH=${PNGC_MATRIX_ARCH:-native}
if [ "$ARCH" = aarch64 ]; then
  TIMEOUT=${PNGC_EMU_TIMEOUT:-4200}
else
  TIMEOUT=${PNGC_EMU_TIMEOUT:-240}
fi
CORE=${PNGC_MATRIX_CORE:-}
VKCORE=${PNGC_VK_CORE:-/tmp/pngc-vulkan-out/dolphin_vulkan_libretro.so}
HOST="$OUT/pngc_emu_host"

if [ "$ARCH" = aarch64 ]; then
  CORE=${CORE:-/tmp/pngc-gles-out/dolphin_libretro.so}
  aarch64-linux-gnu-gcc -O2 "$ROOT/test/emu/pngc_emu_host.c" -ldl -o "$HOST"
  SYSROOT=${PNGC_AARCH64_SYSROOT:-/tmp/aarch64-sysroot}
  export __EGL_VENDOR_LIBRARY_DIRS="$SYSROOT/usr/share/glvnd/egl_vendor.d"
  export LIBGL_DRIVERS_PATH="$SYSROOT/usr/lib/aarch64-linux-gnu/dri"
  export LIBGL_ALWAYS_SOFTWARE=1
  export LD_LIBRARY_PATH="$SYSROOT/usr/lib/aarch64-linux-gnu:$SYSROOT/lib/aarch64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  mkdir -p "$OUT/icd"
  lvp="$SYSROOT/usr/lib/aarch64-linux-gnu/libvulkan_lvp.so"
  api="1.3.275"
  if [ -f "$SYSROOT/usr/lib/aarch64-linux-gnu/pngc-lvp25/libvulkan_lvp.so" ]; then
    lvp="$SYSROOT/usr/lib/aarch64-linux-gnu/pngc-lvp25/libvulkan_lvp.so"
    api="1.4.318"
  fi
  cat > "$OUT/icd/lvp_icd.aarch64.json" <<EOF
{
    "ICD": {
        "api_version": "$api",
        "library_path": "$lvp"
    },
    "file_format_version": "1.0.0"
}
EOF
  export VK_ICD_FILENAMES="$OUT/icd/lvp_icd.aarch64.json"
  export VK_DRIVER_FILES="$VK_ICD_FILENAMES"
else
  CORE=${CORE:-/tmp/pngc-x86-out/dolphin_libretro.so}
  cc -O2 "$ROOT/test/emu/pngc_emu_host.c" -ldl -o "$HOST"
  export LIBGL_ALWAYS_SOFTWARE=1
fi

run_one() {
  name=$1
  core=$2
  backend=$3
  shift 3
  dir="$OUT/$name"
  rm -rf "$dir"
  mkdir -p "$dir"
  printf 'dolphin_gfx_backend=%s\n' "$backend" > "$dir/pngc-override.cfg"
  for kv in "$@"; do
    printf '%s\n' "$kv" >> "$dir/pngc-override.cfg"
  done
  export PNGC_ALLOW_SOFTWARE_GPU=1
  export PNGC_CHECKSUM_OUT="$dir/checksum.txt"
  export PNGC_OPT_OUT="$dir/pngc-opt.json"
  export PNGC_FRAME_HASH_OUT="$dir/core-frame-hashes.txt"
  export PNGC_EMU_BACKEND="$backend"
  export PNGC_EMU_TIMEOUT="$TIMEOUT"
  (
    cd "$dir"
    if [ "$ARCH" = aarch64 ]; then
      qemu-aarch64-static -L "${PNGC_AARCH64_SYSROOT:-/tmp/aarch64-sysroot}" \
        "$HOST" "$core" "$DOL" "$dir" "$FRAMES" "$dir"
    else
      "$HOST" "$core" "$DOL" "$dir" "$FRAMES" "$dir"
    fi
  ) > "$dir/host.txt" 2> "$dir/host.err" || true
}

compare() {
  name=$1
  python3 - "$name" "$OUT/baseline/frame-hashes.txt" "$OUT/$name/frame-hashes.txt" \
    "$OUT/$name/checksum.txt" "$OUT/$name/host.err" << 'PY'
import os, sys
name, base, got, checksum, err = sys.argv[1:6]
def hashes(path):
    if not os.path.isfile(path):
        return []
    rows = []
    for line in open(path):
        parts = line.split()
        if len(parts) >= 2:
            rows.append(parts[1])
    return rows
b = hashes(base)
g = hashes(got)
n = min(len(b), len(g))
match = sum(1 for i in range(n) if b[i] == g[i])
pct = (100.0 * match / n) if n else 0.0
ck = open(checksum).read().strip() if os.path.isfile(checksum) else ""
ok = "yes" if ck == "DF72F8B4" else ("missing" if not ck else "no")
note = "frames %d/%d checksum %s" % (len(g), len(b), ck or "none")
if os.path.isfile(err):
    text = open(err, errors="replace").read()
    if "fast_float=" in text:
        for line in text.splitlines():
            if line.startswith("PNGC opt:"):
                note += "; " + line.strip()
                break
print("%s\t%s\t%.1f\t%s" % (name, ok, pct, note))
PY
}

echo "PNGC emulator matrix. Arch $ARCH. Frames $FRAMES. Not a device result." | tee "$OUT/summary.txt"
echo "option	checksum_ok	frame_hash_match_pct	notes" | tee -a "$OUT/summary.txt"

run_one baseline "$CORE" gles
compare baseline | tee -a "$OUT/summary.txt"

run_one reorder "$CORE" gles dolphin_reorder_code=enabled
run_one places-game "$CORE" gles dolphin_thread_places=game
run_one places-all "$CORE" gles dolphin_thread_places=all
run_one places-cpu3 "$CORE" gles dolphin_thread_places=cpu3
run_one places-split "$CORE" gles dolphin_thread_places=split
run_one places-audio0 "$CORE" gles dolphin_thread_places=audio0
run_one known-copy "$CORE" gles dolphin_known_copy_hash=enabled
run_one known-copy-verify "$CORE" gles dolphin_known_copy_hash=enabled PNGC_KNOWN_COPY_VERIFY=1
run_one fast-routines "$CORE" gles dolphin_fast_routines=enabled
run_one translate-loops "$CORE" gles dolphin_translate_loops=enabled
run_one translate-loops-verify "$CORE" gles dolphin_translate_loops=enabled PNGC_TRANSLATE_LOOPS_VERIFY=1
run_one float-safe "$CORE" gles dolphin_fast_float_moves=enabled
run_one float-unsafe "$CORE" gles dolphin_fast_float_moves=fast-unsafe
run_one float-off "$CORE" gles dolphin_fast_float_moves=disabled
run_one fifo-off "$CORE" gles dolphin_fifo_batches=disabled
run_one fifo-128 "$CORE" gles dolphin_fifo_batches=enabled PNGC_FIFO_BATCH_SIZE=128
run_one fifo-512 "$CORE" gles dolphin_fifo_batches=enabled PNGC_FIFO_BATCH_SIZE=512
run_one run-ahead "$CORE" gles dolphin_run_ahead=enabled
run_one skip-draw-wait "$CORE" gles dolphin_skip_draw_wait=enabled
run_one relax-idle "$CORE" gles dolphin_relax_idle_draw_wait=enabled

for name in reorder places-game places-all places-cpu3 places-split places-audio0 \
  known-copy known-copy-verify fast-routines translate-loops translate-loops-verify \
  float-safe float-unsafe float-off fifo-off fifo-128 fifo-512 run-ahead skip-draw-wait \
  relax-idle
do
  compare "$name" | tee -a "$OUT/summary.txt"
done

if [ "$ARCH" = aarch64 ] && [ -f "$VKCORE" ]; then
  run_one vulkan "$VKCORE" vulkan
  compare vulkan | tee -a "$OUT/summary.txt"
elif [ "$ARCH" != aarch64 ]; then
  echo "vulkan	n/a	0.0	native x86 matrix does not load the aarch64 Vulkan core" | tee -a "$OUT/summary.txt"
else
  echo "vulkan	n/a	0.0	core missing" | tee -a "$OUT/summary.txt"
fi

echo "summary written to $OUT/summary.txt"
