#!/bin/sh
# Back to the start as it was before fast-boot, from the next start on.
B=${BOOT_SPEED_DIR:-/data/boot-speed}; W=${B2_DIR:-/data/baseos2}/frontend-wrap; O=$B/before-fast-boot
[ -f "$O/frontend-wrap" ] || { echo "Fast start: nothing to undo."; exit 1; }
cp -p "$O/frontend-wrap" "$W.new" && sync "$W.new" && mv -f "$W.new" "$W" && cp "$O/mode" "$B/mode" || { echo "Fast start: copying failed, try again."; exit 1; }
echo 0 > "$B/tries"
rm -f "$B/early.sh" "$B/launch.fast.sh" "$B/common.fast.sh" "$B/hook.fast.zb" "$B/menu-warm" "$B/menu-start.so" "$B/menu-profile.so" "$B/menu-picture.so" "$B/menu-picture.so.failed" "$B/parts" "$B/second-card-prefetch" "$B/second-card-prefetch.card" "$B/second-card-prefetch.short"
rm -rf "$O"; sync
echo "The start is as it was before, from the next start on."
