#!/bin/sh
# fast-boot: what can run beside the start scripts. Started once for each start, as early as possible:
# by the system's rcS if it has the fast-boot change, otherwise by frontend-wrap. Only reads, and sets
# the processor's clock. /data/boot-speed/parts says which parts are on.
B=${BOOT_SPEED_DIR:-/data/boot-speed}
[ "$(cat "$B/mode" 2>/dev/null)" = fast ] || exit 0
mkdir /run/fast-boot 2>/dev/null || exit 0 # already running
read -r up _ < /proc/uptime; echo "$up early" >> /run/boot-times
read -r parts < "$B/parts"
part() { case " $parts " in *" $1 "*) ;; *) return 1 ;; esac; }
# Full clock until the menu is there: the menu itself goes back to the automatic setting just before
# its first picture, launch.fast.sh does if no menu comes.
if part clock; then echo performance > /sys/devices/system/cpu/cpufreq/policy0/scaling_governor; fi
if part ahead; then
	export LD_LIBRARY_PATH=/usr/share/nextui/h700/lib MESA_SHADER_CACHE_DIR=/data/mesa-shader-cache MESA_SHADER_CACHE_MAX_SIZE=32M
	"$B/menu-warm" card /mnt/sdcard &
	"$B/menu-warm" start
	"$B/menu-warm" screen &
fi
wait
