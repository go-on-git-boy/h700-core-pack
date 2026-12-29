#!/bin/sh
# Fast start for the RG35XX SP, on top of the faster start that is on the handheld already
# (package 1 of Dec 26 with "faster-start" of Dec 27). Works from the next start.
#   sh install.sh                     all parts: clock ahead quiet
#   sh install.sh "clock quiet"       only these parts (run it again to change them)
#   sh install.sh "clock ahead quiet second"    with the second card's folders read ahead
#   sh install.sh "clock ahead quiet picture"   with the menu's first pictures drawn without the graphics driver
# Way back: sh undo.sh. By itself after two starts in a row without a menu.
cd "$(dirname "$0")" || exit 1
B=${BOOT_SPEED_DIR:-/data/boot-speed}; W=${B2_DIR:-/data/baseos2}/frontend-wrap; O=$B/before-fast-boot
parts=${1:-clock ahead quiet}
sum() { sha256sum "$1" 2>/dev/null | cut -d' ' -f1; }
no() { echo "Fast start: $1. Left as it was."; exit 1; }
for p in $parts; do case "$p" in clock|ahead|quiet|second|picture) ;; *) no "there is no part called $p" ;; esac; done
[ -x /usr/bin/baseos ] || no "this is for the new system (BaseOS 2) only"
sha256sum -c SHA256SUMS >/dev/null 2>&1 || no "a file of this package is damaged"
grep -q '^# boot-speed:' "$W" 2>/dev/null && [ -f "$B/launch.first.sh" ] && [ -f "$B/common.timed.sh" ] && [ -f "$B/hook.first.zb" ] ||
	no "the faster start of Dec 27 is not on the handheld"
if [ "$(sum "$W")" != "$(sum files/frontend-wrap)" ]; then
	grep -q '^fast() {$' "$W" || case "$(sum "$W")" in
	12ac0b15508eeace61435548843ed7ebf542789e88cbf1d0656b4b09d8fa6737) # the version this was made from; it is the way back
		mkdir -p "$O" && cp -p "$W" "$B/mode" "$O/" && sync "$O/frontend-wrap" "$O/mode" || no "no room for the way back" ;;
	*) no "frontend-wrap is another version than this was made for" ;;
	esac
fi
put() { cp "$1" "$2.new" && chmod 755 "$2.new" && sync "$2.new" && mv -f "$2.new" "$2"; }
for f in early.sh launch.fast.sh common.fast.sh hook.fast.zb menu-warm menu-start.so menu-picture.so; do put files/$f "$B/$f" || no "copying failed"; done
rm -f "$B/menu-picture.so.failed" "$B/second-card-prefetch.short"; echo "$parts" > "$B/parts" && put files/frontend-wrap "$W" || no "copying failed"
echo fast > "$B/mode"; echo 0 > "$B/tries"
# The menu of this start has opened the second card's folders already: note where they are, for the first fast start.
card2=$(awk '$2 ~ "/Roms/[.]card2$" { print $1; exit }' /proc/mounts)
[ ! -b "$card2" ] || { /usr/sbin/baseos-prefetch record "$B/second-card-prefetch" "$card2" && "$B/menu-warm" note "$B/second-card-prefetch"; }
sync
echo "Fast start is in, with: $parts. It works from the next start."
