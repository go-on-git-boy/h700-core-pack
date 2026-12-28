#!/bin/sh
# LED Control with the sleep light in it. "Lights while it's on" is the LED Control from before.
cd "$(dirname "$0")" || exit 1
SD=${SD:-${SDCARD_PATH:-/mnt/SDCARD}}
SET="$SD/.userdata/shared/sleep-light.txt"
P=${MODULE_DIR:-/sys/module/sleep_light}/parameters
T=${TMP_DIR:-/tmp}/sleep-light-menu
lights() { sh ./lights.sh; }
for LIST in "$SD/Tools/h700/New System.pak/bin/minui-list" "$SD/Tools/h700/Core Updater.pak/bin/minui-list" none; do [ ! -x "$LIST" ] || break; done
# Not the new system, or the driver isn't there: as before
if [ "$LIST" = none ] || [ ! -e "$P/mode" ]; then lights; exit $?; fi
mkdir -p "$T"
pick() { # title; the lines are in $T/menu
	: > "$T/out"
	"$LIST" --format text --file "$T/menu" --title "$1" --write-location "$T/out" --disable-auto-sleep >/dev/null 2>&1 && cat "$T/out"
}
look=breathe bright=normal long=same
[ ! -f "$SET" ] || while IFS='=' read -r k v; do
	case "$k=$v" in
	look=breathe|look=slow|look=flash|look=steady|look=off) look=$v ;;
	bright=low|bright=normal|bright=high) bright=$v ;;
	long=same|long=steady|long=dark) long=$v ;;
	esac
done < "$SET"
name() { # what a choice is called on the screen
	case "$1" in
	breathe) echo "Breathe" ;; slow) echo "Breathe slowly" ;; flash) echo "Short flash" ;; steady) echo "Steady, dim" ;; off) echo "Off" ;;
	low) echo "Low" ;; normal) echo "Normal" ;; high) echo "High" ;;
	esac
}
long_name() { case "$1" in same) echo "Same light" ;; steady) echo "Steady, dim" ;; dark) echo "Dark" ;; esac; }
save() { printf 'look=%s\nbright=%s\nlong=%s\n' "$look" "$bright" "$long" > "$SET.new" && sync "$SET.new" && mv -f "$SET.new" "$SET"; }
show() { # the choice on the real light for some seconds
	case "$bright" in low) l=12 ;; high) l=100 ;; *) l=40 ;; esac
	echo $l > "$P/level"; echo "$look" > "$P/mode"
	[ ! -f "$T/pid" ] || kill "$(cat "$T/pid")" 2>/dev/null
	( sleep "${SHOW:-8}"; echo off > "$P/mode"; rm -f "$T/pid" ) </dev/null >/dev/null 2>&1 &
	echo $! > "$T/pid"
}
sleep_light() {
	while :; do
		printf 'Look: %s\nBrightness: %s\nLong sleep: %s\nShow it now\n' "$(name $look)" "$(name $bright)" "$(long_name $long)" > "$T/menu"
		case "$(pick "Sleep light")" in
		Look*)
			for c in breathe slow flash steady off; do name $c; done > "$T/menu"
			got=$(pick "Look while asleep")
			for c in breathe slow flash steady off; do [ "$got" != "$(name $c)" ] || { look=$c; save; show; }; done ;;
		Brightness*)
			for c in low normal high; do name $c; done > "$T/menu"
			got=$(pick "Brightness")
			for c in low normal high; do [ "$got" != "$(name $c)" ] || { bright=$c; save; show; }; done ;;
		Long*)
			for c in same steady dark; do long_name $c; done > "$T/menu"
			got=$(pick "Light in long sleep")
			for c in same steady dark; do [ "$got" != "$(long_name $c)" ] || { long=$c; save; }; done ;;
		Show*) show ;;
		*) return ;;
		esac
	done
}
while :; do
	printf "Sleep light\nLights while it's on\n" > "$T/menu"
	case "$(pick "LED Control")" in
	Sleep*) sleep_light ;;
	Lights*) lights ;;
	*) break ;;
	esac
done
exit 0
