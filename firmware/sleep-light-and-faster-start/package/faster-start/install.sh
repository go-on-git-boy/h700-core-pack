#!/bin/sh
# Faster start, on top of the firmware project's package 1 (boot-speed-20261226), which has to be on the
# handheld already. Works from the next start. Way back: sh undo.sh. The main install.sh runs this one too.
cd "$(dirname "$0")" || exit 1
B=${BOOT_SPEED_DIR:-/data/boot-speed}; W=${B2_DIR:-/data/baseos2}/frontend-wrap; O=$B/before-faster-start
sum() { sha256sum "$1" 2>/dev/null | cut -d' ' -f1; }
no() { echo "Faster start: $1. Left as it was."; exit 1; }
grep -q '^# boot-speed:' "$W" 2>/dev/null && [ -f "$B/launch.first.sh" ] || no "package 1 (boot-speed) is not on the handheld"
if [ "$(sum "$W")" != "$(sum frontend-wrap)" ]; then
	# only over versions this was made from: the first one and the one with the corrected start check
	[ "$(grep -c '^go() {$' "$W")" = 1 ] && ! grep -q '^nowait() {$' "$W" || no "frontend-wrap is a newer version than this was made for"
	[ "$(sum "$B/hook.first.zb")" = 541d5515a2b30f7e9337b6ea0d75e726758d2dac82912ef84e36f339fad5fdc7 ] || no "hook.first.zb is another version"
	mkdir -p "$O" && cp -p "$W" "$B/hook.first.zb" "$B/mode" "$O/" && sync "$O/frontend-wrap" "$O/hook.first.zb" "$O/mode" || no "no room for the way back"
fi
put() { cp "$1" "$2.new" && chmod 755 "$2.new" && sync "$2.new" && mv -f "$2.new" "$2"; }
put hook.first.zb "$B/hook.first.zb" && put frontend-wrap "$W" || no "copying failed"
echo first > "$B/mode"; echo 0 > "$B/tries"; sync
echo "Faster start is in. It works from the next start."
