#!/bin/sh
# Snapshot, swap, or restore the installed PNGC core and the NextUI files a
# bench run might touch. The shipped filename and path stay:
#   /mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so
# That file is the PNGC H700 core. A candidate build is copied onto that same
# path only after the original has been backed up.
#   pak:   /mnt/sdcard/Emus/h700/NGC.pak
#   saves: /mnt/SDCARD/Saves/NGC
#   log:   /mnt/sdcard/.userdata/h700/logs/NGC.txt
# Per-game configs, user-reported: .userdata/.../config/h700/<TAG>-<core>/
#
#   pngc_rollback.sh snapshot CORE OUTDIR [NEXTUI_ROOT]
#   pngc_rollback.sh swap CANDIDATE INSTALLED OUTDIR [NEXTUI_ROOT]
#   pngc_rollback.sh restore OUTDIR

set -eu

cmd=${1:-}
if [ "$cmd" != snapshot ] && [ "$cmd" != restore ] && [ "$cmd" != swap ]; then
	echo "usage: pngc_rollback.sh snapshot CORE OUTDIR [NEXTUI_ROOT]" >&2
	echo "       pngc_rollback.sh swap CANDIDATE INSTALLED OUTDIR [NEXTUI_ROOT]" >&2
	echo "       pngc_rollback.sh restore OUTDIR" >&2
	exit 2
fi

copy_if() {
	src=$1
	dst=$2
	if [ -e "$src" ]; then
		mkdir -p "$(dirname "$dst")"
		cp -a "$src" "$dst"
		echo "saved $src"
	else
		echo "missing $src"
	fi
}

restore_if() {
	src=$1
	dst=$2
	if [ -e "$src" ]; then
		rm -rf "$dst"
		mkdir -p "$(dirname "$dst")"
		cp -a "$src" "$dst"
		echo "restored $dst"
	fi
}

if [ "$cmd" = swap ]; then
	CAND=${2:-}
	INST=${3:-}
	OUT=${4:-}
	ROOT=${5:-}
	if [ -z "$CAND" ] || [ -z "$INST" ] || [ -z "$OUT" ]; then
		echo "usage: pngc_rollback.sh swap CANDIDATE INSTALLED OUTDIR [NEXTUI_ROOT]" >&2
		exit 2
	fi
	if [ ! -f "$CAND" ]; then
		echo "missing candidate $CAND" >&2
		exit 2
	fi
	if [ ! -f "$INST" ]; then
		echo "missing installed PNGC core $INST" >&2
		exit 2
	fi
	# Back up the installed PNGC core before any replacement.
	if [ ! -f "$OUT/rollback/core.so" ]; then
		sh "$0" snapshot "$INST" "$OUT" "$ROOT"
	fi
	if [ ! -f "$OUT/rollback/core.so" ]; then
		echo "backup of $INST failed; not swapping" >&2
		exit 2
	fi
	if [ "$CAND" != "$INST" ]; then
		cp -a "$CAND" "$INST"
		echo "swapped $CAND onto $INST"
	else
		echo "candidate is already $INST"
	fi
	exit 0
fi

if [ "$cmd" = snapshot ]; then
	CORE=${2:-}
	OUT=${3:-}
	ROOT=${4:-}
	if [ -z "$CORE" ] || [ -z "$OUT" ]; then
		echo "usage: pngc_rollback.sh snapshot CORE OUTDIR [NEXTUI_ROOT]" >&2
		exit 2
	fi
	mkdir -p "$OUT/rollback"
	copy_if "$CORE" "$OUT/rollback/core.so"
	copy_if "${CORE%.so}.info" "$OUT/rollback/core.info"
	if [ -n "$ROOT" ]; then
		copy_if "$ROOT/Tools/h700/PNGC Bench.pak/launch.sh" "$OUT/rollback/nextui-bench-launch.sh"
		copy_if "$ROOT/Emus/h700/NGC.pak/launch.sh" "$OUT/rollback/ngc-launch.sh"
		copy_if "$ROOT/Emus/h700/NGC.pak/default.cfg" "$OUT/rollback/ngc-default.cfg"
		copy_if "$ROOT/Saves/NGC" "$OUT/rollback/Saves-NGC"
		copy_if "$ROOT/.userdata/h700/logs/NGC.txt" "$OUT/rollback/NGC.txt"
		: > "$OUT/rollback/layout.txt"
		echo "nextui_root=$ROOT" >> "$OUT/rollback/layout.txt"
		for d in "$ROOT"/.userdata/*/config/h700/NGC-* "$ROOT"/.userdata/config/h700/NGC-*; do
			[ -d "$d" ] || continue
			copy_if "$d" "$OUT/rollback/config-$(basename "$d")"
			echo "config=$d" >> "$OUT/rollback/layout.txt"
		done
	else
		: > "$OUT/rollback/layout.txt"
	fi
	echo "core=$CORE" >> "$OUT/rollback/layout.txt"
	echo "snapshot written to $OUT/rollback"
	exit 0
fi

OUT=${2:-}
if [ -z "$OUT" ] || [ ! -d "$OUT/rollback" ]; then
	echo "missing snapshot in OUTDIR/rollback" >&2
	exit 2
fi
CORE=""
ROOT=""
[ -f "$OUT/rollback/layout.txt" ] && CORE=$(sed -n 's/^core=//p' "$OUT/rollback/layout.txt")
[ -f "$OUT/rollback/layout.txt" ] && ROOT=$(sed -n 's/^nextui_root=//p' "$OUT/rollback/layout.txt")
if [ -n "$CORE" ] && [ -f "$OUT/rollback/core.so" ]; then
	cp -a "$OUT/rollback/core.so" "$CORE"
	echo "restored $CORE"
fi
if [ -n "$CORE" ] && [ -f "$OUT/rollback/core.info" ]; then
	cp -a "$OUT/rollback/core.info" "${CORE%.so}.info"
fi
if [ -n "$ROOT" ]; then
	restore_if "$OUT/rollback/nextui-bench-launch.sh" "$ROOT/Tools/h700/PNGC Bench.pak/launch.sh"
	restore_if "$OUT/rollback/ngc-launch.sh" "$ROOT/Emus/h700/NGC.pak/launch.sh"
	restore_if "$OUT/rollback/ngc-default.cfg" "$ROOT/Emus/h700/NGC.pak/default.cfg"
	restore_if "$OUT/rollback/Saves-NGC" "$ROOT/Saves/NGC"
	restore_if "$OUT/rollback/NGC.txt" "$ROOT/.userdata/h700/logs/NGC.txt"
	if [ -f "$OUT/rollback/layout.txt" ]; then
		sed -n 's/^config=//p' "$OUT/rollback/layout.txt" | while IFS= read -r d; do
			[ -n "$d" ] || continue
			restore_if "$OUT/rollback/config-$(basename "$d")" "$d"
		done
	fi
fi
echo "rollback finished."
