#!/bin/sh
# RG35XX SP device runner. POSIX sh / busybox. Does not invent sysfs values.
# Usage:
#   pngc_device.sh CORE DOL OUTDIR [RETROARCH]
# Environment:
#   PNGC_REPS (default 5), PNGC_WARMUP (default 1), PNGC_CONFIGS (file of option lines)
# Each config is one line: name opt=value opt=value
# Empty PNGC_CONFIGS runs a baseline with core defaults.

set -eu

CORE=${1:-}
DOL=${2:-}
OUT=${3:-}
RA=${4:-retroarch}

if [ -z "$CORE" ] || [ -z "$DOL" ] || [ -z "$OUT" ]; then
	echo "usage: pngc_device.sh CORE DOL OUTDIR [RETROARCH]" >&2
	exit 2
fi

REPS=${PNGC_REPS:-5}
WARMUP=${PNGC_WARMUP:-1}
CONFIGS=${PNGC_CONFIGS:-}

mkdir -p "$OUT"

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

run_one() {
	name=$1
	shift
	cfgdir="$OUT/$name"
	mkdir -p "$cfgdir"
	optfile="$cfgdir/core-options.cfg"
	: > "$optfile"
	for pair in "$@"; do
		key=${pair%%=*}
		val=${pair#*=}
		printf '%s = "%s"\n' "$key" "$val" >> "$optfile"
	done
	i=0
	total=$((WARMUP + REPS))
	while [ "$i" -lt "$total" ]; do
		tag="warmup"
		[ "$i" -ge "$WARMUP" ] && tag="rep"
		bench="$cfgdir/${tag}-$i.json"
		{
			echo "config $name run $i"
			read_sysfs
		} > "$cfgdir/${tag}-$i.sysfs.txt"
		PNGC_BENCH=${PNGC_BENCH:-1}
		PNGC_BENCH_OUT=$bench
		PNGC_BENCH_TRACE="$cfgdir/${tag}-$i.trace.json"
		export PNGC_BENCH PNGC_BENCH_OUT PNGC_BENCH_TRACE
		start=$(date +%s)
		set +e
		if [ -s "$optfile" ]; then
			"$RA" -L "$CORE" "$DOL" --appendconfig "$optfile" > "$cfgdir/${tag}-$i.log" 2>&1
		else
			"$RA" -L "$CORE" "$DOL" > "$cfgdir/${tag}-$i.log" 2>&1
		fi
		rc=$?
		set -e
		end=$(date +%s)
		{
			echo "returncode=$rc"
			echo "wall_seconds=$((end - start))"
			read_sysfs
		} >> "$cfgdir/${tag}-$i.sysfs.txt"
		i=$((i + 1))
	done
}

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

echo "wrote $OUT"
echo "No measurement is claimed until these files are collected from the handheld."
