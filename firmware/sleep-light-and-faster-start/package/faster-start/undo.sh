#!/bin/sh
# Puts package 1's own files and setting back, as they were before faster start.
B=${BOOT_SPEED_DIR:-/data/boot-speed}; W=${B2_DIR:-/data/baseos2}/frontend-wrap; O=$B/before-faster-start
[ -f "$O/frontend-wrap" ] || { echo "Faster start was not in."; exit 0; }
for f in "$W" "$B/hook.first.zb" "$B/mode"; do cp -p "$O/${f##*/}" "$f.new" && sync "$f.new" && mv -f "$f.new" "$f" || exit 1; done
echo 0 > "$B/tries"; rm -f "$O/frontend-wrap" "$O/hook.first.zb" "$O/mode"; rmdir "$O"; sync
echo "Faster start is out. The next start is as before."
