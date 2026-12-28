#!/bin/sh
# Sleep light and faster start for the RG35XX SP. Run on the handheld in the new system: sh install.sh
# The light works at once, the faster start from the next start. No change to the system image.
# Only one of the two: sh install.sh light, or sh faster-start/install.sh. Way back for both: sh undo.sh
cd "$(dirname "$0")" || exit 1
SD=${SD:-$(readlink -f "${SDCARD_PATH:-/mnt/SDCARD}")}
[ -x "${NEW_MARK:-/usr/bin/baseos}" ] || { echo "Not the new system. Nothing done."; exit 1; }
grep -q rg35xxsp "${MODEL_FILE:-/proc/device-tree/compatible}" || { echo "Not an RG35XX SP. Nothing done."; exit 1; }
[ "$(uname -r)" = "${KERNEL:-7.3.1-baseos2+}" ] || { echo "Another kernel ($(uname -r)): the driver has to be built for it. Nothing done."; exit 1; }
sha256sum -c SHA256SUMS >/dev/null 2>&1 || { echo "The copy is damaged. Nothing done."; exit 1; }
put() { mkdir -p "$(dirname "$2")" && cp "$1" "$2.new" && chmod 755 "$2.new" && sync "$2.new" && mv -f "$2.new" "$2"; }
D="$SD/.userdata/shared/sleep-light"
for f in sleep-light.ko sleep-lightd start.sh; do put files/$f "$D/$f" || { echo "Copying failed."; exit 1; }; done
put files/hook.sh "$SD/.userdata/h700/.hooks/boot.d/5-sleep-light.sh" || exit 1
L="$SD/Tools/h700/LedControl.pak"
if [ -f "$L/launch.sh" ]; then
	# lights.sh is LED Control's own starter. Installing again must not put ours in its place.
	grep -q 'sleep light in it' "$L/launch.sh" || put "$L/launch.sh" "$L/lights.sh" || exit 1
	put files/launch.sh "$L/launch.sh" || exit 1
else echo "LED Control is not on the card: the light works, but its choices can't be opened."; fi
sync
sh "$D/start.sh"
tail -n 1 "$SD/.userdata/h700/logs/sleep-light.txt"
[ "${1:-}" = light ] || sh faster-start/install.sh
