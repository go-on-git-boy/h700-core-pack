#!/bin/sh
# RG35XX SP device runner. POSIX sh / BusyBox. Does not invent sysfs values.
# Works with RetroArch and with the NextUI/BaseOS layout. Python is not required
# on the handheld.
#
# Usage:
#   pngc_device.sh CORE DOL OUTDIR [FRONTEND]
#   pngc_device.sh opt-matrix CORE DOL OUTDIR [FRONTEND]
#   pngc_device.sh pgo-collect CORE DOL OUTDIR [FRONTEND]
#
# FRONTEND is retroarch, minarch, host, or auto (default).
# Environment:
#   PNGC_FRONTEND, PNGC_REPS (default 5), PNGC_WARMUP (default 1)
#   PNGC_WINDOW_SECONDS (default 60 for timed windows; PurMark waits for the check)
#   PNGC_CONFIGS (file of option lines: name opt=value ...)
#   PNGC_TIMEOUT (seconds to wait for a self-finishing run, default 240)
#   PNGC_THERMAL_MAX_MC (millidegrees, default 70000)
#   PNGC_THERMAL_WAIT (seconds, default 90)
#   PNGC_SAVE_ROOT (dedicated save/config dir; never the user's Saves/)
#   PNGC_DRY_RUN=1 writes configs and does not launch a frontend
#   PNGC_KEEP_SWAP=1 leaves a swapped candidate at the installed path
# The installed PNGC core stays named dolphin_libretro.so at
# Roms/.card2/.emulators/cores/. A different CORE is copied onto that path
# only after the original is backed up.

set -eu

MODE=standard
case ${1:-} in
	opt-matrix|pgo-collect|standard)
		MODE=$1
		shift
		;;
esac

CORE=${1:-}
DOL=${2:-}
OUT=${3:-}
FRONTEND=${4:-${PNGC_FRONTEND:-auto}}

REPS=${PNGC_REPS:-5}
WARMUP=${PNGC_WARMUP:-1}
CONFIGS=${PNGC_CONFIGS:-}
# PurMark waits for SAME RUN CHECK. A timed window is separate and defaults to 60 s
# when PNGC_TIMED=1. PNGC_WINDOW_SECONDS overrides either choice.
if [ "${PNGC_TIMED:-0}" = 1 ]; then
	WINDOW=${PNGC_WINDOW_SECONDS:-60}
else
	WINDOW=${PNGC_WINDOW_SECONDS:-0}
fi
TIMEOUT=${PNGC_TIMEOUT:-240}
THERMAL_MAX=${PNGC_THERMAL_MAX_MC:-70000}
THERMAL_WAIT=${PNGC_THERMAL_WAIT:-90}
DRY=${PNGC_DRY_RUN:-0}

mkdir -p "$OUT"
SAVE_ROOT=${PNGC_SAVE_ROOT:-$OUT/isolated-saves}
mkdir -p "$SAVE_ROOT/saves" "$SAVE_ROOT/system" "$SAVE_ROOT/userdata" "$SAVE_ROOT/logs"

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PACK=$(CDPATH= cd -- "$HERE/.." && pwd)

have() {
	command -v "$1" >/dev/null 2>&1
}

python_on_device() {
	# info.txt from the handheld lists no python binary or process.
	if have python3; then
		echo python3
	elif have python; then
		echo python
	else
		echo none
	fi
}

sd_root() {
	if [ -n "${SDCARD_PATH:-}" ] && [ -d "$SDCARD_PATH" ]; then
		echo "$SDCARD_PATH"
	elif [ -f /mnt/SDCARD/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1 ]; then
		echo /mnt/SDCARD
	elif [ -f /mnt/sdcard/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1 ]; then
		echo /mnt/sdcard
	elif [ -d /mnt/SDCARD ]; then
		echo /mnt/SDCARD
	elif [ -d /mnt/sdcard ]; then
		echo /mnt/sdcard
	else
		echo /mnt/SDCARD
	fi
}

default_core() {
	SD=$(sd_root)
	for c in \
		"$SD/Roms/.card2/.emulators/cores/dolphin_libretro.so" \
		/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so \
		/mnt/SDCARD/Roms/.card2/.emulators/cores/dolphin_libretro.so
	do
		[ -f "$c" ] && echo "$c" && return 0
	done
	return 1
}

# Live process on the handheld:
# ld-linux-aarch64.so.1 --argv0 minarch.elf --library-path ... minarch.elf CORE ROM
launch_minarch() {
	core=$1
	rom=$2
	log=$3
	SD=$(sd_root)
	LD="$SD/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1"
	LIBPATH="$SD/.userdata/shared/runtime/glibc-2.39:$SD/.system/h700/lib:/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu"
	MA="$SD/.system/h700/bin/minarch.elf"
	if [ -f "$LD" ] && [ -f "$MA" ]; then
		"$LD" --argv0 minarch.elf --library-path "$LIBPATH" "$MA" "$core" "$rom" > "$log" 2>&1 &
	elif [ -n "${MINARCH:-}" ]; then
		"$MINARCH" "$core" "$rom" > "$log" 2>&1 &
	else
		echo "minarch loader not found under $SD" >&2
		return 2
	fi
	echo $!
}

find_minarch() {
	SD=$(sd_root)
	if [ -f "$SD/.system/h700/bin/minarch.elf" ]; then
		echo "$SD/.system/h700/bin/minarch.elf"
		return 0
	fi
	return 1
}

find_host() {
	for p in \
		"${PNGC_HOST:-}" \
		"$HERE/pngc_host" \
		"$PACK/nextui/pngc_host" \
		./pngc_host
	do
		[ -n "$p" ] && [ -x "$p" ] && echo "$p" && return 0
	done
	return 1
}

find_retroarch() {
	for p in "${RETROARCH:-}" retroarch retroarch.elf; do
		[ -n "$p" ] || continue
		if [ -x "$p" ] || have "$p"; then
			echo "$p"
			return 0
		fi
	done
	return 1
}

resolve_frontend() {
	want=$1
	if [ "$want" = auto ]; then
		# This firmware's minarch already ran Dolphin with EGL, GBM and GLES.
		if find_minarch >/dev/null; then
			echo minarch
			return
		fi
		if find_retroarch >/dev/null; then
			echo retroarch
			return
		fi
		echo host
		return
	fi
	echo "$want"
}

if [ -z "$CORE" ]; then
	CORE=$(default_core || true)
fi

if [ -z "$CORE" ] || [ -z "$DOL" ] || [ -z "$OUT" ]; then
	echo "usage: pngc_device.sh [standard|opt-matrix|pgo-collect] CORE DOL OUTDIR [FRONTEND]" >&2
	exit 2
fi

INSTALLED=$(default_core || true)
SWAPPED=0
ROLLBACK="$HERE/pngc_rollback.sh"

FRONTEND=$(resolve_frontend "$FRONTEND")

read_temp_mc() {
	max=unavailable
	if [ -d /sys/class/thermal ]; then
		for z in /sys/class/thermal/thermal_zone*; do
			[ -r "$z/temp" ] || continue
			t=$(cat "$z/temp" 2>/dev/null || echo "")
			case $t in
				''|*[!0-9-]*) continue ;;
			esac
			if [ "$max" = unavailable ] || [ "$t" -gt "$max" ]; then
				max=$t
			fi
		done
	fi
	echo "$max"
}

thermal_gate() {
	waited=0
	while [ "$waited" -le "$THERMAL_WAIT" ]; do
		t=$(read_temp_mc)
		if [ "$t" = unavailable ]; then
			echo "thermal_gate=unavailable"
			return 0
		fi
		if [ "$t" -le "$THERMAL_MAX" ]; then
			echo "thermal_gate=ok temp_mc=$t waited=$waited"
			return 0
		fi
		sleep 2
		waited=$((waited + 2))
	done
	echo "thermal_gate=timeout temp_mc=$(read_temp_mc) waited=$waited"
	return 1
}

read_sysfs() {
	freq=unavailable
	for p in /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq \
		/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_cur_freq; do
		if [ -r "$p" ]; then
			freq=$(cat "$p" 2>/dev/null || echo unavailable)
			break
		fi
	done
	echo "cpu_freq_khz=$freq"
	if [ -d /sys/class/thermal ]; then
		for z in /sys/class/thermal/thermal_zone*; do
			[ -d "$z" ] || continue
			name=unavailable
			temp=unavailable
			[ -r "$z/type" ] && name=$(cat "$z/type" 2>/dev/null || echo unavailable)
			[ -r "$z/temp" ] && temp=$(cat "$z/temp" 2>/dev/null || echo unavailable)
			echo "thermal $name $temp"
		done
	else
		echo "thermal unavailable"
	fi
	if [ -r /proc/stat ]; then
		# BusyBox awk is not assumed. Record the raw first lines.
		sed -n '1,5p' /proc/stat | while IFS= read -r line; do
			echo "procstat $line"
		done
	else
		echo "procstat unavailable"
	fi
	if [ -d /sys/class/power_supply ]; then
		for s in /sys/class/power_supply/*; do
			[ -d "$s" ] || continue
			st=unavailable
			on=unavailable
			[ -r "$s/status" ] && st=$(cat "$s/status" 2>/dev/null || echo unavailable)
			[ -r "$s/online" ] && on=$(cat "$s/online" 2>/dev/null || echo unavailable)
			echo "power $(basename "$s") status=$st online=$on"
		done
	else
		echo "power unavailable"
	fi
}

write_override() {
	file=$1
	shift
	: > "$file"
	echo "# PNGC override file. The core reads this without the frontend." >> "$file"
	echo "dolphin_bench=enabled" >> "$file"
	echo "PNGC_AUTO_EXIT=1" >> "$file"
	echo "dolphin_reorder_code=disabled" >> "$file"
	echo "dolphin_thread_places=disabled" >> "$file"
	echo "dolphin_known_copy_hash=disabled" >> "$file"
	echo "dolphin_fast_routines=disabled" >> "$file"
	echo "dolphin_translate_loops=disabled" >> "$file"
	echo "dolphin_fast_float_moves=enabled" >> "$file"
	echo "dolphin_fifo_batches=enabled" >> "$file"
	echo "dolphin_run_ahead=disabled" >> "$file"
	echo "dolphin_skip_draw_wait=disabled" >> "$file"
	for pair in "$@"; do
		key=${pair%%=*}
		val=${pair#*=}
		printf '%s=%s\n' "$key" "$val" >> "$file"
	done
}

cpu_stat_line() {
	if [ -r /proc/stat ]; then
		sed -n '1,5p' /proc/stat
	else
		echo "unavailable"
	fi
}

sample_run() {
	sysfs_file=$1
	{
		echo "sample $(date +%s)"
		echo "temp_mc=$(read_temp_mc)"
		cpu_stat_line | while IFS= read -r line; do
			echo "procstat $line"
		done
	} >> "$sysfs_file"
}

write_retroarch_opts() {
	file=$1
	shift
	: > "$file"
	for pair in "$@"; do
		key=${pair%%=*}
		val=${pair#*=}
		printf '%s = "%s"\n' "$key" "$val" >> "$file"
	done
}

wait_for_done() {
	pid=$1
	checkfile=$2
	limit=$3
	sysfs_file=$4
	n=0
	while [ "$n" -lt "$limit" ]; do
		if [ -s "$checkfile" ]; then
			return 0
		fi
		if ! kill -0 "$pid" 2>/dev/null; then
			return 0
		fi
		if [ -n "$sysfs_file" ] && [ $((n % 5)) -eq 0 ]; then
			sample_run "$sysfs_file"
		fi
		sleep 1
		n=$((n + 1))
	done
	return 1
}

stop_pid() {
	pid=$1
	if kill -0 "$pid" 2>/dev/null; then
		kill "$pid" 2>/dev/null || true
		sleep 1
		kill -9 "$pid" 2>/dev/null || true
	fi
}

launch_frontend() {
	cfgdir=$1
	optfile=$2
	raopt=$3
	log=$4
	checksum=$5
	bench=$6
	# Isolated dirs: do not write the user's saves or settings.
	PNGC_OVERRIDE_FILE=$optfile
	PNGC_CHECKSUM_OUT=$checksum
	PNGC_BENCH=${PNGC_BENCH:-1}
	PNGC_BENCH_OUT=$bench
	PNGC_BENCH_TRACE="$cfgdir/trace.json"
	PNGC_AUTO_EXIT=1
	PNGC_FRAME_HASH_OUT="$cfgdir/frame-hash.txt"
	if [ "$WINDOW" -gt 0 ]; then
		PNGC_WINDOW_SECONDS=$WINDOW
		export PNGC_WINDOW_SECONDS
	fi
	export PNGC_OVERRIDE_FILE PNGC_CHECKSUM_OUT PNGC_BENCH PNGC_BENCH_OUT
	export PNGC_BENCH_TRACE PNGC_AUTO_EXIT PNGC_FRAME_HASH_OUT
	if [ "$MODE" = pgo-collect ]; then
		GCOV_PREFIX=${GCOV_PREFIX:-$OUT/gcda}
		GCOV_PREFIX_STRIP=${GCOV_PREFIX_STRIP:-99}
		export GCOV_PREFIX GCOV_PREFIX_STRIP
		mkdir -p "$GCOV_PREFIX"
	fi
	case $FRONTEND in
		retroarch)
			RA=$(find_retroarch || echo retroarch)
			if [ -s "$raopt" ]; then
				"$RA" -L "$CORE" "$DOL" --appendconfig "$raopt" > "$log" 2>&1 &
			else
				"$RA" -L "$CORE" "$DOL" > "$log" 2>&1 &
			fi
			echo $!
			;;
		minarch)
			# Same loader line the firmware uses. Options come from PNGC_OVERRIDE_FILE.
			# Do not rewrite NGC.pak, Saves/NGC, or per-game minarch configs.
			launch_minarch "$CORE" "$DOL" "$log"
			;;
		host)
			HOST=$(find_host || echo "")
			if [ -z "$HOST" ]; then
				echo "pngc_host is missing; build nextui/pngc_host.c for aarch64" >&2
				return 2
			fi
			NOVIDEO=${NOVIDEO:-1}
			export NOVIDEO
			"$HOST" "$CORE" "$DOL" "$cfgdir/host" "$TIMEOUT" "$SAVE_ROOT/system" > "$log" 2>&1 &
			echo $!
			;;
		*)
			echo "unknown frontend $FRONTEND" >&2
			return 2
			;;
	esac
}

run_one() {
	name=$1
	shift
	cfgdir="$OUT/$name"
	mkdir -p "$cfgdir"
	optfile="$cfgdir/pngc-override.cfg"
	raopt="$cfgdir/core-options.cfg"
	write_override "$optfile" "$@"
	write_retroarch_opts "$raopt" "$@"
	i=0
	total=$((WARMUP + REPS))
	while [ "$i" -lt "$total" ]; do
		tag="warmup"
		[ "$i" -ge "$WARMUP" ] && tag="rep"
		bench="$cfgdir/${tag}-$i.json"
		checksum="$cfgdir/${tag}-$i.checksum"
		rm -f "$checksum"
		{
			echo "config $name run $i frontend=$FRONTEND python=$(python_on_device)"
			if [ "$DRY" = 1 ]; then
				echo "thermal_gate=skipped-dry-run"
			else
				thermal_gate || true
			fi
			read_sysfs
		} > "$cfgdir/${tag}-$i.sysfs.txt"
		if [ "$DRY" = 1 ]; then
			echo "dry-run $name $tag $i" >> "$cfgdir/${tag}-$i.sysfs.txt"
			echo "DF72F8B4" > "$checksum"
			i=$((i + 1))
			continue
		fi
		start=$(date +%s)
		set +e
		pid=$(launch_frontend "$cfgdir" "$optfile" "$raopt" "$cfgdir/${tag}-$i.log" "$checksum" "$bench")
		rc_launch=$?
		set -e
		if [ "$rc_launch" -ne 0 ]; then
			echo "returncode=$rc_launch" >> "$cfgdir/${tag}-$i.sysfs.txt"
			i=$((i + 1))
			continue
		fi
		set +e
		wait_for_done "$pid" "$checksum" "$TIMEOUT" "$cfgdir/${tag}-$i.sysfs.txt"
		done_rc=$?
		set -e
		stop_pid "$pid"
		wait "$pid" 2>/dev/null || true
		end=$(date +%s)
		got=unavailable
		[ -s "$checksum" ] && got=$(tr -d ' \r\n' < "$checksum")
		SD=$(sd_root)
		for ngc in \
			"$SD/.userdata/h700/logs/NGC.txt" \
			/mnt/sdcard/.userdata/h700/logs/NGC.txt \
			/mnt/SDCARD/.userdata/h700/logs/NGC.txt
		do
			if [ -f "$ngc" ]; then
				cp -a "$ngc" "$cfgdir/${tag}-$i.NGC.txt"
				break
			fi
		done
		{
			echo "returncode=$done_rc"
			echo "wall_seconds=$((end - start))"
			echo "checksum=$got"
			echo "same_run_check_ok=$([ "$got" = DF72F8B4 ] && echo yes || echo no)"
			echo "checksum_file=$checksum"
			read_sysfs
		} >> "$cfgdir/${tag}-$i.sysfs.txt"
		i=$((i + 1))
	done
}

write_matrix() {
	file=$1
	cat > "$file" <<'EOF'
baseline
reorder dolphin_reorder_code=enabled
thread_game dolphin_thread_places=game
thread_all dolphin_thread_places=all
thread_cpu3 dolphin_thread_places=cpu3
thread_split dolphin_thread_places=split
thread_audio0 dolphin_thread_places=audio0
known_copy dolphin_known_copy_hash=enabled
fast_routines dolphin_fast_routines=enabled
translate_loops dolphin_translate_loops=enabled
fast_float_off dolphin_fast_float_moves=disabled
fifo_off dolphin_fifo_batches=disabled
run_ahead dolphin_run_ahead=enabled
skip_draw_wait dolphin_skip_draw_wait=enabled
handheld3 dolphin_run_ahead=enabled dolphin_reorder_code=enabled dolphin_known_copy_hash=enabled
EOF
}

protect_user_state() {
	SD=$(sd_root)
	SNAP="$OUT/user-state"
	mkdir -p "$SNAP"
	for p in \
		"$SD/Saves/NGC" \
		"$SD/Emus/h700/NGC.pak" \
		"$SD/.userdata/h700/logs/NGC.txt"
	do
		if [ -e "$p" ]; then
			mkdir -p "$SNAP$(dirname "$p")"
			cp -a "$p" "$SNAP$p"
		fi
	done
	# User-reported per-game configs: .userdata/.../config/h700/<TAG>-<core>/
	# info.txt does not list that directory. Copy any NGC-* config dir that exists.
	for d in "$SD"/.userdata/*/config/h700/NGC-* "$SD"/.userdata/config/h700/NGC-*; do
		[ -d "$d" ] || continue
		mkdir -p "$SNAP$(dirname "$d")"
		cp -a "$d" "$SNAP$d"
	done
}

restore_user_state() {
	SD=$(sd_root)
	SNAP="$OUT/user-state"
	[ -d "$SNAP" ] || return 0
	for p in \
		"$SD/Saves/NGC" \
		"$SD/Emus/h700/NGC.pak" \
		"$SD/.userdata/h700/logs/NGC.txt"
	do
		if [ -e "$SNAP$p" ]; then
			rm -rf "$p"
			mkdir -p "$(dirname "$p")"
			cp -a "$SNAP$p" "$p"
		fi
	done
	for d in "$SNAP$SD"/.userdata/*/config/h700/NGC-* "$SNAP$SD"/.userdata/config/h700/NGC-*; do
		[ -d "$d" ] || continue
		rel=${d#"$SNAP"}
		rm -rf "$rel"
		mkdir -p "$(dirname "$rel")"
		cp -a "$d" "$rel"
	done
}

if [ "$DRY" != 1 ]; then
	protect_user_state
	# Keep the shipped name and path. Back up the installed PNGC core first.
	if [ -n "$INSTALLED" ] && [ -f "$INSTALLED" ] && [ -f "$ROLLBACK" ]; then
		sh "$ROLLBACK" swap "$CORE" "$INSTALLED" "$OUT" "$(sd_root)"
		CORE=$INSTALLED
		SWAPPED=1
	fi
fi

{
	echo "frontend=$FRONTEND"
	echo "python=$(python_on_device)"
	echo "mode=$MODE"
	echo "save_root=$SAVE_ROOT"
	echo "window_seconds=$WINDOW"
	echo "timed=${PNGC_TIMED:-0}"
	echo "core=$CORE"
	echo "installed_core=${INSTALLED:-unavailable}"
	echo "swapped=$SWAPPED"
	echo "dol=$DOL"
	if command -v sha256sum >/dev/null 2>&1; then
		set -- $(sha256sum "$CORE")
		echo "core_sha256=$1"
		set -- $(sha256sum "$DOL")
		echo "dol_sha256=$1"
	else
		echo "core_sha256=unavailable"
		echo "dol_sha256=unavailable"
	fi
	echo "sd_root=$(sd_root)"
	echo "minarch_launch=ld-linux-aarch64.so.1 --argv0 minarch.elf --library-path glibc-2.39:h700/lib minarch.elf CORE ROM"
} > "$OUT/device-meta.txt"

if [ "$MODE" = opt-matrix ] && [ -z "$CONFIGS" ]; then
	CONFIGS="$OUT/opt-matrix.configs"
	write_matrix "$CONFIGS"
fi

if [ "$MODE" = pgo-collect ]; then
	REPS=1
	WARMUP=0
	PNGC_BENCH=${PNGC_BENCH:-0}
	export PNGC_BENCH
fi

if [ -n "$CONFIGS" ] && [ -f "$CONFIGS" ]; then
	while IFS= read -r line || [ -n "$line" ]; do
		[ -z "$line" ] && continue
		# shellcheck disable=SC2086
		set -- $line
		name=$1
		shift
		run_one "$name" "$@"
	done < "$CONFIGS"
else
	run_one baseline
fi

compare_frame_hashes() {
	base="$OUT/baseline/frame-hash.txt"
	[ -f "$base" ] || return 0
	: > "$OUT/frame-hash-compare.txt"
	for cfg in "$OUT"/*; do
		[ -d "$cfg" ] || continue
		name=$(basename "$cfg")
		[ "$name" = baseline ] && continue
		[ "$name" = user-state ] && continue
		[ "$name" = isolated-saves ] && continue
		other="$cfg/frame-hash.txt"
		if [ ! -f "$other" ]; then
			echo "$name missing" >> "$OUT/frame-hash-compare.txt"
			continue
		fi
		if cmp -s "$base" "$other"; then
			echo "$name match" >> "$OUT/frame-hash-compare.txt"
		else
			echo "$name differ" >> "$OUT/frame-hash-compare.txt"
		fi
	done
}

compare_frame_hashes

if [ "$DRY" != 1 ]; then
	if [ "$SWAPPED" = 1 ] && [ "${PNGC_KEEP_SWAP:-0}" != 1 ] && [ -f "$ROLLBACK" ]; then
		sh "$ROLLBACK" restore "$OUT"
	fi
	restore_user_state
fi

echo "wrote $OUT"
echo "No measurement is claimed until these files are collected from the handheld."
if [ "$(python_on_device)" = none ]; then
	echo "This device has no Python. Results stay as the BusyBox text and checksum files."
fi
