#!/bin/sh
# Starts the sleep light: the driver, then the small program that notices sleep. Runs from memory, so
# that the card can be let go. If two starts in a row don't get through this, the third leaves it out.
D=$(dirname "$0")
SD=${SD:-$(readlink -f "${SDCARD_PATH:-/mnt/SDCARD}")}
RUN=${RUN_DIR:-/run/sleep-light}
TRIES=${TRIES_FILE:-/data/sleep-light-tries}
MODULE=${MODULE_DIR:-/sys/module/sleep_light}
NODEEP=${NODEEP_FILE:-/data/no-deep-sleep}
LOG="$SD/.userdata/h700/logs/sleep-light.txt"
[ -x "${NEW_MARK:-/usr/bin/baseos}" ] || exit 0
grep -q rg35xxsp "${MODEL_FILE:-/proc/device-tree/compatible}" 2>/dev/null || exit 0
say() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }
tries=0; [ ! -s "$TRIES" ] || read -r tries < "$TRIES"
case "$tries" in ''|*[!0-9]*) tries=0 ;; esac
if [ "$tries" -ge 2 ]; then
	echo 0 > "$TRIES"; say "two starts in a row were cut short here: left out this time"; exit 0
fi
echo $((tries + 1)) > "$TRIES"; sync "$TRIES"
: > "$LOG"
mkdir -p "$RUN" && cp "$D/sleep-light.ko" "$D/sleep-lightd" "$RUN/" && chmod 755 "$RUN/sleep-lightd" || { say "could not copy"; exit 1; }
if [ ! -d "$MODULE" ]; then
	insmod "$RUN/sleep-light.ko" 2>> "$LOG" || { say "the driver does not fit this system ($(uname -r))"; echo 0 > "$TRIES"; exit 1; }
fi
killall sleep-lightd 2>/dev/null
"$RUN/sleep-lightd" "$SD/.userdata/shared/sleep-light.txt" "$MODULE/parameters" "$NODEEP" </dev/null >/dev/null 2>&1 &
p=$!
sleep "${SETTLE:-8}"
if kill -0 $p 2>/dev/null; then say "running"; else say "the program ended"; fi
echo 0 > "$TRIES"
