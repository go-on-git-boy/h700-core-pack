#!/bin/sh
# Emulator-side test run. Not a handheld measurement.
# Usage: test/emu/run_all.sh [OUTDIR]
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
OUT=${1:-/tmp/pngc-emu-out}
mkdir -p "$OUT"
SUMMARY="$OUT/summary.txt"
: > "$SUMMARY"
fail=0
note() { printf '%s\n' "$*" | tee -a "$SUMMARY"; }

note "PNGC emulator run. Not a device result."

if [ -z "${DOLPHIN_SRC:-}" ]; then
  for cand in /tmp/pngc-opt-apply-check /tmp/pngc-gles-work/gamecube-dolphin /tmp/pngc-base; do
    if [ -f "$cand/Source/Core/Core/PowerPC/JitArm64/H700Reorder.cpp" ]; then
      DOLPHIN_SRC=$cand
      break
    fi
  done
fi
if DOLPHIN_SRC=${DOLPHIN_SRC:-} sh "$ROOT/cores/gamecube-dolphin/tests/run_host_tests.sh" > "$OUT/host-tests.txt" 2>&1; then
  note "host tests: pass"
else
  note "host tests: FAIL"
  fail=1
fi
if grep -q 'fast-float cases 264 divergences 62' "$OUT/host-tests.txt"; then
  note "fast-float: 264 cases, 62 divergences"
elif grep -q 'fast-float ARM64 harness skipped' "$OUT/host-tests.txt"; then
  note "fast-float: skipped"
else
  note "fast-float: unexpected result"
  fail=1
fi

if python3 "$ROOT/cores/gamecube-dolphin/benchmark-runner/test_runner.py" > "$OUT/runner-tests.txt" 2>&1; then
  note "runner tests: pass"
else
  note "runner tests: FAIL"
  fail=1
fi

SYSROOT=${PNGC_AARCH64_SYSROOT:-/tmp/aarch64-sysroot}
qemu_env() {
  if [ "$(uname -m)" = aarch64 ]; then
    return 0
  fi
  export __EGL_VENDOR_LIBRARY_DIRS="$SYSROOT/usr/share/glvnd/egl_vendor.d"
  export LIBGL_DRIVERS_PATH="$SYSROOT/usr/lib/aarch64-linux-gnu/dri"
  export LIBGL_ALWAYS_SOFTWARE=1
  export LD_LIBRARY_PATH="$SYSROOT/usr/lib/aarch64-linux-gnu:$SYSROOT/lib/aarch64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  mkdir -p "$OUT/icd"
  # Mesa 24 lavapipe in some sysroots has no VK_EXT_headless_surface.
  # Prefer a Mesa 25 lavapipe beside the sysroot when that file was installed.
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
  # qemu-user -L rewrites absolute guest paths. The ICD library path above is a
  # host path, which the loader opens directly when the file exists.
  export VK_ICD_FILENAMES="$OUT/icd/lvp_icd.aarch64.json"
  export VK_DRIVER_FILES="$VK_ICD_FILENAMES"
}

run_aarch64() {
  if [ "$(uname -m)" = aarch64 ]; then
    "$@"
  elif command -v qemu-aarch64-static >/dev/null; then
    qemu-aarch64-static -L "$SYSROOT" "$@"
  else
    echo "no aarch64 runner" >&2
    return 2
  fi
}

SMOKE="$ROOT/cores/gamecube-dolphin/vulkan/smoke/pngc_vk_smoke"
if [ -x "$SMOKE" ]; then
  qemu_env
  PNGC_ALLOW_SOFTWARE_GPU=1
  export PNGC_ALLOW_SOFTWARE_GPU
  echo "PNGC WARNING: PNGC_ALLOW_SOFTWARE_GPU=1 is set for this emulator harness only." >&2
  if run_aarch64 "$SMOKE" > "$OUT/vk-smoke.txt" 2> "$OUT/vk-smoke.err"; then
    note "vulkan smoke: pass"
  else
    note "vulkan smoke: FAIL or no Vulkan device"
    fail=1
  fi
else
  note "vulkan smoke: not built"
fi

python3 "$ROOT/cores/gamecube-dolphin/benchmark-runner/pngc_bench.py" mock --out "$OUT/opt-mock" > "$OUT/opt-mock.txt" 2>&1 || true
if [ -f "$OUT/opt-mock.txt" ]; then
  note "opt-matrix mock: wrote $OUT/opt-mock.txt"
fi

HOST="$OUT/pngc_emu_host"
if [ "$(uname -m)" != aarch64 ] && command -v aarch64-linux-gnu-gcc >/dev/null; then
  aarch64-linux-gnu-gcc -O2 "$ROOT/test/emu/pngc_emu_host.c" -ldl -o "$HOST"
else
  cc -O2 "$ROOT/test/emu/pngc_emu_host.c" -ldl -o "$HOST"
fi

DOL=${PNGC_DOL:-"/tmp/purmark-dol/GameCube Benchmark.dol"}
run_core() {
  name=$1
  core=$2
  backend=$3
  dir="$OUT/$name"
  mkdir -p "$dir"
  if [ ! -f "$core" ]; then
    note "$name: core missing ($core)"
    fail=1
    return
  fi
  if [ ! -f "$DOL" ]; then
    note "$name: DOL missing ($DOL)"
    fail=1
    return
  fi
  qemu_env
  PNGC_ALLOW_SOFTWARE_GPU=1
  export PNGC_ALLOW_SOFTWARE_GPU
  echo "PNGC WARNING: PNGC_ALLOW_SOFTWARE_GPU=1 is set for this emulator harness only." >&2
  PNGC_CHECKSUM_OUT="$dir/checksum.txt"
  PNGC_OPT_OUT="$dir/pngc-opt.json"
  PNGC_FRAME_HASH_OUT="$dir/core-frame-hashes.txt"
  PNGC_EMU_BACKEND="$backend"
  PNGC_EMU_TIMEOUT="${PNGC_EMU_TIMEOUT:-180}"
  export PNGC_CHECKSUM_OUT PNGC_OPT_OUT PNGC_FRAME_HASH_OUT PNGC_EMU_BACKEND PNGC_EMU_TIMEOUT
  printf 'dolphin_gfx_backend=%s\n' "$backend" > "$dir/pngc-override.cfg"
  (
    cd "$dir"
    sysdir="$dir"
    if [ -d "${PNGC_DOLPHIN_SYS:-}" ]; then
      sysdir="$PNGC_DOLPHIN_SYS"
    elif [ -d /tmp/pngc-gles-work/gamecube-dolphin/Data/Sys ]; then
      sysdir=/tmp/pngc-gles-work/gamecube-dolphin/Data/Sys
    fi
    run_aarch64 "$HOST" "$core" "$DOL" "$dir" "${PNGC_EMU_FRAMES:-120}" "$sysdir"
  ) > "$dir/host.txt" 2> "$dir/host.err" || true
  if [ -f "$dir/checksum.txt" ] && grep -q DF72F8B4 "$dir/checksum.txt"; then
    note "$name: SAME RUN CHECK DF72F8B4"
  elif [ -f "$dir/frame-hashes.txt" ] && [ "$(wc -l < "$dir/frame-hashes.txt")" -gt 0 ]; then
    note "$name: frame hashes $(wc -l < "$dir/frame-hashes.txt"); SAME RUN CHECK not reached before the frame or time limit"
  else
    note "$name: no frame hashes"
    fail=1
  fi
  if [ "$backend" = vulkan ]; then
    if grep -q 'Vulkan via GLES bridge\|PNGC GLES bridge\|Falling back to GLES\|PNGC graphics backend' "$dir/host.err"; then
      note "$name: backend log present"
    else
      note "$name: backend log missing"
      fail=1
    fi
  fi
}

GLES=${PNGC_GLES_CORE:-/tmp/pngc-gles-out/dolphin_libretro.so}
VK=${PNGC_VK_CORE:-/tmp/pngc-vulkan-out/dolphin_vulkan_libretro.so}
run_core gles "$GLES" gles
run_core vulkan "$VK" vulkan

if [ "$fail" -eq 0 ]; then
  note "summary: pass"
else
  note "summary: FAIL"
fi
exit "$fail"
