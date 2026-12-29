#!/bin/sh
# fast-boot's copy of NextUI's common/launch.sh. launch.fast.sh sets PLATFORM and SDCARD_PATH first.

export BIOS_PATH="$SDCARD_PATH/Bios"
export ROMS_PATH="$SDCARD_PATH/Roms"
export SAVES_PATH="$SDCARD_PATH/Saves"
export CHEATS_PATH="$SDCARD_PATH/Cheats"
export SYSTEM_PATH="$SDCARD_PATH/.system/$PLATFORM"
export CORES_PATH="$SYSTEM_PATH/cores"
export USERDATA_PATH="$SDCARD_PATH/.userdata/$PLATFORM"
export SHARED_USERDATA_PATH="$SDCARD_PATH/.userdata/shared"
export LOGS_PATH="$USERDATA_PATH/logs"
# A program isn't started at all if its log can't be written, so on a locked card the
# menu would never come up.
# Emptying the old logs first is what shows an error in the card's file table.
use_writable_logs() {
	[ -d "$LOGS_PATH" ] || mkdir -p "$LOGS_PATH" 2>/dev/null
	( for log in launch.txt keymon.txt batmon.txt audiomon.txt nextui.txt .writable; do : > "$LOGS_PATH/$log"; done ) 2>/dev/null && return
	export LOGS_PATH=/tmp/logs
	mkdir -p "$LOGS_PATH"
}
use_writable_logs
export HOOKS_PATH="$USERDATA_PATH/.hooks"
export HOME="$USERDATA_PATH"

. "$SYSTEM_PATH/bin/governor.sh"

check_power_requests() {
	if [ -f /tmp/poweroff ]; then
		device_poweroff
		exit 0
	fi
	if [ -f /tmp/reboot ]; then
		device_reboot
		exit 0
	fi
}

prepare_launch() {
	check_power_requests
	for dir in "$BIOS_PATH" "$ROMS_PATH" "$SAVES_PATH" "$CHEATS_PATH" \
		"$LOGS_PATH" "$HOOKS_PATH" "$SHARED_USERDATA_PATH/.minui"; do
		[ -d "$dir" ] || mkdir -p "$dir"
	done
}

read_radio_settings() {
	local key value digits action
	WIFI_ACTION=stop
	BLUETOOTH_ACTION=stop
	[ -r "$SHARED_USERDATA_PATH/minuisettings.txt" ] || return 0
	while IFS='=' read -r key value || [ -n "$key" ]; do
		[ "$key" = wifi ] || [ "$key" = bluetooth ] || continue

		# CFG_sync writes 0 or 1. Match CFG_init's %i for hand-edited values
		# without evaluating settings as shell expressions.
		value=${value#"${value%%[![:space:]]*}"}
		value=${value#[+-]}
		case "$value" in
			0[xX]*) digits=${value#??}; digits=${digits%%[![:xdigit:]]*} ;;
			0*) digits=${value%%[!0-7]*} ;;
			[1-9]*) digits=1 ;;
			*) continue ;;
		esac
		case "$digits" in
			*[!0]*) action=start ;;
			*) action=stop ;;
		esac
		case "$key" in
			wifi) WIFI_ACTION=$action ;;
			bluetooth) BLUETOOTH_ACTION=$action ;;
		esac
	done < "$SHARED_USERDATA_PATH/minuisettings.txt"
}

run_hooks() {
	local hook
	for hook in "$HOOKS_PATH/$1"/*.sh; do
		[ -f "$hook" ] || continue
		"$SYSTEM_PATH/bin/run_hooks.sh" "$1"
		return
	done
}

launch_pak() {
	export HOOK_EMU_PATH="$1" HOOK_ROM_PATH="${2-}"
	HOOK_TYPE=pak
	[ "$#" -gt 1 ] && HOOK_TYPE=rom
	HOOK_LAST=
	if [ -f /tmp/last.txt ]; then
		IFS= read -r HOOK_LAST < /tmp/last.txt || true
	fi
	export HOOK_CMD HOOK_TYPE HOOK_LAST

	run_hooks pre-launch.d
	"$@"
	run_hooks post-launch.d
}

launch_next() {
	local HOOK_CMD=
	[ -f /tmp/next ] || return 0
	if [ -e /run/newer-programs.started ]; then # the newer emulator and tools are put in place after the menu
		rm -f /run/newer-programs.started
		n=0
		while [ ! -e /run/newer-programs.all ] && [ "$n" -lt 100 ]; do sleep 0.1; n=$((n + 1)); done
	fi
	# queueNext writes quoted paths without a trailing newline. Only a
	# newline in the input requires reading beyond the first line.
	if IFS= read -r HOOK_CMD < /tmp/next; then
		HOOK_CMD=$(cat /tmp/next)
	fi
	if [ -n "$HOOK_CMD" ]; then
		# A syntax error in eval can terminate its shell. Keep cleanup in the parent.
		( eval "launch_pak $HOOK_CMD" ) || true
	fi
	rm -f /tmp/next
	set_governor auto
}

log_launch() {
	if [ -n "${LAUNCH_LOG:-}" ]; then
		echo "launch: $1 $(date)" >> "$LAUNCH_LOG"
	fi
}

# At the first menu, and later only if a second card is in or was: without one this
# starts no program.
refresh_second_card() {
	if [ -e /run/second-card ]; then
		read -r card2 < /run/second-card
		if [ "$card2" = none ]; then
			set -- /sys/class/block/mmcblk[1-9]
			[ -e "$1" ] || return 0
		fi
	fi
	sh "$SDCARD_PATH/.system/common/second-card.sh"
}

# The start scripts (hooks) for the first menu, as run_hooks.sh runs them: those named .sync.sh one
# after the other, the menu waits for them. frontend-wrap has started the one for newer programs already.
is_skipped() { [ "$1" -ef /usr/share/nextui/skip.sh ]; } # laid over a script that only fits the old kernel
first_hooks() ( # its own shell: the names set here are for the hooks only
	export HOOK_PHASE=boot HOOK_CATEGORY=boot.d
	for hook in "$HOOKS_PATH"/boot.d/*.sync.sh; do
		[ -f "$hook" ] && ! is_skipped "$hook" || continue
		if [ "${hook##*/}" = 3-newer-programs.sync.sh ] && [ -e /run/newer-programs.started ]; then
			n=0
			while [ ! -e /run/newer-programs.ready ] && [ "$n" -lt 250 ]; do sleep 0.02; n=$((n + 1)); done
			continue
		fi
		( "$hook" ) > /dev/null 2>&1 || true
	done
)
later_hooks() (
	export HOOK_PHASE=boot HOOK_CATEGORY=boot.d
	for hook in "$HOOKS_PATH"/boot.d/*.sh; do
		case "$hook" in *.sync.sh) continue ;; esac
		[ -f "$hook" ] && ! is_skipped "$hook" || continue
		( "$hook" ) > /dev/null 2>&1 &
	done
)

run_nextui() {
	# The platform has already run the user's auto.sh.
	first_hooks
	stamp hooks-done
	cd "$SYSTEM_PATH/paks/MinUI.pak" || exit 1
	: > /tmp/nextui_exec
	while [ -f /tmp/nextui_exec ]; do
		if [ -e /run/second-card.started ]; then
			rm -f /run/second-card.started
			n=0 # frontend-wrap started it for this first menu
			while [ ! -e /run/second-card.ready ] && [ "$n" -lt 150 ]; do sleep 0.02; n=$((n + 1)); done
		else
			refresh_second_card
		fi
		stamp second-card-done
		( : > "$LOGS_PATH/nextui.txt" ) 2>/dev/null || { export LOGS_PATH=/tmp/logs; mkdir -p "$LOGS_PATH"; }
		# The buttons' program must have made the shared settings, or the menu would become their keeper.
		n=0
		while [ ! -e /dev/shm/SharedSettings ] && [ "$n" -lt 50 ]; do sleep 0.02; n=$((n + 1)); done
		: > /run/menu-starting
		stamp nextui
		if [ -e /run/menu-up ] || [ ! -s "$B/menu-start.so" ]; then
			nextui.elf > "$LOGS_PATH/nextui.txt" 2>&1
			status=$?
		else # the first one of this start: says when its picture is there
			with="$B/menu-start.so"
			[ ! -s "$B/menu-profile.so" ] || with="$with $B/menu-profile.so" # only for a measuring start
			case " $(cat "$B/parts" 2>/dev/null) " in # first pictures without the graphics driver
				*" picture "*) [ ! -s "$B/menu-picture.so" ] || with="$with $B/menu-picture.so" ;;
			esac
			LD_PRELOAD="$with" nextui.elf > "$LOGS_PATH/nextui.txt" 2>&1
			status=$?
			: > /run/menu-up
			case "$status" in # it crashed: from now on without that part
				132|134|135|136|139) [ "$with" = "${with#*menu-picture}" ] || mv "$B/menu-picture.so" "$B/menu-picture.so.failed" ;;
			esac
		fi
		log_launch "nextui.elf exited $status"
		[ "$status" = 0 ] || sleep 1
		launch_next
		check_power_requests
	done
	device_poweroff
}
