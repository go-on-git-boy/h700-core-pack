#!/bin/sh
# Host unit tests. Not a handheld measurement.
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DOLPHIN=${DOLPHIN_SRC:-/tmp/dolphin-src}
OUT=${TMPDIR:-/tmp}/pngc-host-tests
mkdir -p "$OUT"

g++ -std=c++20 -O0 -I "$DOLPHIN/Source/Core" \
	"$HERE/test_reorder.cpp" "$DOLPHIN/Source/Core/Core/PowerPC/JitArm64/H700Reorder.cpp" \
	-o "$OUT/test_reorder"
"$OUT/test_reorder"

g++ -std=c++20 -O0 "$HERE/test_float.cpp" -o "$OUT/test_float"
"$OUT/test_float"

g++ -std=c++20 -O0 "$HERE/test_routines.cpp" -o "$OUT/test_routines"
"$OUT/test_routines"

g++ -std=c++20 -O0 "$HERE/test_fifo.cpp" -o "$OUT/test_fifo"
"$OUT/test_fifo"

g++ -std=c++20 -O0 "$HERE/test_overrides.cpp" -o "$OUT/test_overrides"
"$OUT/test_overrides"

# Device scripts stay POSIX.
sh -n "$HERE/../benchmark-runner/pngc_device.sh"
sh -n "$HERE/../benchmark-runner/pngc_rollback.sh"
sh -n "$HERE/../nextui/PNGC Bench.pak/launch.sh"
sh -n "$HERE/../nextui/NGC.pak/launch.sh"
sh -n "$HERE/../nextui/GC.pak/launch.sh"
grep -q 'ld-linux-aarch64.so.1' "$HERE/../benchmark-runner/pngc_device.sh"
grep -q 'Roms/.card2/.emulators/cores/dolphin_libretro.so' "$HERE/../nextui/PNGC Bench.pak/launch.sh"
grep -q 'Emus/h700/NGC.pak' "$HERE/../benchmark-runner/pngc_rollback.sh"

# Dry-run the BusyBox runner. No frontend, no device claim.
CORE="$OUT/fake.so"
DOL="$OUT/fake.dol"
: > "$CORE"
: > "$DOL"
PNGC_DRY_RUN=1 PNGC_REPS=5 PNGC_WARMUP=0 \
	sh "$HERE/../benchmark-runner/pngc_device.sh" opt-matrix "$CORE" "$DOL" "$OUT/dry" host
test -f "$OUT/dry/baseline/rep-0.checksum"
grep -q DF72F8B4 "$OUT/dry/baseline/rep-0.checksum"
test -f "$OUT/dry/opt-matrix.configs"
grep -q 'python=' "$OUT/dry/device-meta.txt"
grep -q 'minarch_launch=ld-linux-aarch64.so.1' "$OUT/dry/device-meta.txt"

# Rollback snapshot/restore of a fake core. Saves stay untouched.
mkdir -p "$OUT/saves-user"
echo keep > "$OUT/saves-user/game.sav"
sh "$HERE/../benchmark-runner/pngc_rollback.sh" snapshot "$CORE" "$OUT/rb"
echo changed > "$CORE"
sh "$HERE/../benchmark-runner/pngc_rollback.sh" restore "$OUT/rb"
grep -q keep "$OUT/saves-user/game.sav"

# Swap keeps the installed filename and backs up the original first.
INST="$OUT/installed/dolphin_libretro.so"
CAND="$OUT/candidate/dolphin_libretro.so"
mkdir -p "$OUT/installed" "$OUT/candidate"
echo original-pngc > "$INST"
echo candidate-pngc > "$CAND"
sh "$HERE/../benchmark-runner/pngc_rollback.sh" swap "$CAND" "$INST" "$OUT/swap"
grep -q candidate-pngc "$INST"
test -f "$OUT/swap/rollback/core.so"
grep -q original-pngc "$OUT/swap/rollback/core.so"
sh "$HERE/../benchmark-runner/pngc_rollback.sh" restore "$OUT/swap"
grep -q original-pngc "$INST"

echo "host tests ok"
