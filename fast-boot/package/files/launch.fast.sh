#!/bin/sh
# fast-boot: the menu's launcher (MinUI.pak/launch.sh with common/launch.sh) in the order that brings the
# menu up first, for the RG35XX SP on BaseOS 2. frontend-wrap runs it instead of the original only while
# the originals are the versions this was made from. It stays the launcher until switching off.
B=/data/boot-speed
export PLATFORM="h700"
stamp() { read -r bt _ < /proc/uptime && echo "$bt $1" >> /run/boot-times; }
stamp launch
REAL_SDCARD_PATH="/mnt/sdcard"
COMPAT_SDCARD_PATH="/mnt/SDCARD"
[ -e "$COMPAT_SDCARD_PATH/.system" ] || { . "$REAL_SDCARD_PATH/.system/h700/bin/h700-init.sh"; h700_mount_sdcard; }
export SDCARD_PATH="$COMPAT_SDCARD_PATH"
. "$B/common.fast.sh"
LAUNCH_LOG="$LOGS_PATH/launch.txt"
. "$SYSTEM_PATH/bin/h700-init.sh"

export PATH="$SYSTEM_PATH/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
export LD_LIBRARY_PATH="$SYSTEM_PATH/lib:/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu:$LD_LIBRARY_PATH"
h700_setup_runtime

device_poweroff() { poweroff; sleep 30; }
device_reboot() { reboot; sleep 30; }
prepare_launch

. "$SYSTEM_PATH/bin/h700-device.sh"
[ -n "$RGXX_MODEL" ] || read -r RGXX_MODEL < /mnt/vendor/bin/dmenu.bin # one line of text on this system
h700_export_device
export IS_NEXT="yes"
h700_init_leds

read -r FAST_PARTS < "$B/parts"
part() { case " $FAST_PARTS " in *" $1 "*) ;; *) return 1 ;; esac; }
# Without the full clock from the start (early.sh), the automatic one is set here, as before.
part clock || set_governor auto

# The buttons' program comes before the menu: it is the one that keeps the shared settings.
keymon.elf > "$LOGS_PATH/keymon.txt" 2>&1 &
[ ! -e "$USERDATA_PATH/.asoundrc" ] || rm -f "$USERDATA_PATH/.asoundrc"
read_radio_settings
stamp exports

# Everything the menu doesn't need waits until its first picture is on the screen, or for eight
# seconds if none comes.
{
	n=0
	while part quiet && [ ! -e /run/menu-up ] && [ $n -lt 80 ]; do sleep 0.1; n=$((n + 1)); done
	{ echo "launch: starting $(date)"; } >> "$LAUNCH_LOG"
	log_runtime_state
	h700_prepare_stock_os
	"$SYSTEM_PATH/etc/wifi/wifi_init.sh" "$WIFI_ACTION" > /dev/null 2>&1 &
	later_hooks &
	{ # the other newer programs, and then the battery logger, which can be one of them
		[ ! -e /run/newer-programs.ready ] || sh "$B/hook.fast.zb" later
		: > /run/newer-programs.all
		batmon.elf > "$LOGS_PATH/batmon.txt" 2>&1
	} > /dev/null 2>&1 &
	# audiomon and Bluetooth need the message bus
	ensure_system_dbus || echo "launch: system D-Bus unavailable; audio device monitoring may be disabled" >> "$LAUNCH_LOG"
	audiomon.elf > "$LOGS_PATH/audiomon.txt" 2>&1 &
	"$SYSTEM_PATH/etc/bluetooth/bt_init.sh" "$BLUETOOTH_ACTION" > /dev/null 2>&1
} &
# No menu and no game after 15 seconds: don't stay at the full clock.
{
	sleep 15
	[ -e /run/menu-up ] || pidof minarch.elf > /dev/null || set_governor auto
} &

AUTO_PATH="$USERDATA_PATH/auto.sh"
if [ -f "$AUTO_PATH" ]; then
	"$AUTO_PATH"
fi

run_nextui
