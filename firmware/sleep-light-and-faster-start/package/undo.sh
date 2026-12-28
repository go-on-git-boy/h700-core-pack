#!/bin/sh
# Takes the sleep light and the faster start out again. The light's driver stays in memory, switched off, until the next start.
SD=${SD:-$(readlink -f "${SDCARD_PATH:-/mnt/SDCARD}")}
P=${MODULE_DIR:-/sys/module/sleep_light}/parameters/mode
N=${NODEEP_FILE:-/data/no-deep-sleep}
killall sleep-lightd 2>/dev/null
[ ! -e "$P" ] || echo off > "$P"
[ "$(cat "$N" 2>/dev/null)" != sleep-light ] || rm -f "$N"
L="$SD/Tools/h700/LedControl.pak"
[ ! -f "$L/lights.sh" ] || mv -f "$L/lights.sh" "$L/launch.sh"
rm -f "$SD/.userdata/h700/.hooks/boot.d/5-sleep-light.sh" "$SD/.userdata/shared/sleep-light.txt" "${TRIES_FILE:-/data/sleep-light-tries}"
rm -f "$SD/.userdata/shared/sleep-light/sleep-light.ko" "$SD/.userdata/shared/sleep-light/sleep-lightd" "$SD/.userdata/shared/sleep-light/start.sh"
rmdir "$SD/.userdata/shared/sleep-light" 2>/dev/null
sync
echo "The sleep light is out."
sh "$(dirname "$0")/faster-start/undo.sh"
