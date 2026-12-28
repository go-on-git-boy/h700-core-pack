#!/bin/sh
# Sleep light. Not in the way of the menu: it starts a little later, on its own.
[ -x /usr/bin/baseos ] || exit 0
S="$(readlink -f "${SDCARD_PATH:-/mnt/SDCARD}")/.userdata/shared/sleep-light/start.sh"
[ -f "$S" ] || exit 0
( sleep 5; exec sh "$S" ) </dev/null >/dev/null 2>&1 &
exit 0
