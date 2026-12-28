#!/bin/bash
# How long the start scripts hold up the menu, with the image's own launcher parts and the card's real start
# scripts. Stand-ins: insmod (0.6 s), sha/kernel name checks pass, the card is a folder. Runs in its own mounts.
# start-test.sh WRAP HOOK LABEL ; needs ROOT (root image tree), BAT (battery-3b's card folder), ZB (menu update files)
[ -n "$IN" ] || exec env IN=1 unshare -m --propagation private "$0" "$@"
set -e
T=$(mktemp -d); mount -t tmpfs t $T; SD=$T/sd; mkdir -p $SD/.system $T/run $T/data/boot-speed $T/data/baseos2 $T/bin $T/tmp $T/ov/{u,w}
cp -r $ROOT/usr/share/nextui/common $SD/.system/; cp -r $ROOT/usr/share/nextui/h700 $SD/.system/h700
mkdir -p $SD/.userdata/h700/.hooks/boot.d $SD/.userdata/h700/.hooks/pre-launch.d $SD/.userdata/h700/logs $SD/.userdata/shared/newer-programs
cp -r $BAT/.userdata $SD/; cp $ZB/2-*.sh $ZB/3-*.sh $SD/.userdata/h700/.hooks/boot.d/; cp -r $ZB/programs $SD/.userdata/shared/newer-programs/files 2>/dev/null || true
cp $ZB/programs/list $SD/.userdata/shared/newer-programs/list 2>/dev/null || cp $(find $ZB -name list | head -1) $SD/.userdata/shared/newer-programs/list; echo on > $SD/.userdata/shared/newer-programs/state
chmod +x $SD/.userdata/h700/.hooks/boot.d/*
printf '#!/bin/sh\nsleep 0.5\necho pre-done >> %s/pre\n' $T > $SD/.userdata/h700/.hooks/pre-launch.d/a.sh; chmod +x $SD/.userdata/h700/.hooks/pre-launch.d/a.sh
printf '#!/bin/sh\necho 7.3.1-baseos2+\n' > $T/bin/uname; printf '#!/bin/sh\nsleep 0.6\necho loaded >> %s/loaded\n' $T > $T/bin/insmod
printf '#!/bin/sh\necho reading >> %s/reading; sleep 100\n' $T > $T/bin/reader; chmod +x $T/bin/*
mount -t overlay o -o lowerdir=/usr/bin,upperdir=$T/ov/u,workdir=$T/ov/w /usr/bin; printf '#!/bin/sh\n' > /usr/bin/baseos; chmod +x /usr/bin/baseos
# the reader is an ARM program: a stand-in with its checksum in the start script
cp $T/bin/reader $SD/.userdata/shared/battery/battery-reading; s=$(sha256sum < $T/bin/reader | cut -d' ' -f1)
sed -i "s/c654af750ada4be5657c355a6aade4ee0b515a29dfacdabf4bb2eaf50f5d3d0e/$s/" $SD/.userdata/h700/.hooks/boot.d/6-*.sh
cp "$1" $T/data/baseos2/frontend-wrap; cp "$2" $T/data/boot-speed/hook.first.zb; echo first > $T/data/boot-speed/mode; echo 0 > $T/data/boot-speed/tries; chmod 755 $T/data/boot-speed/* $T/data/baseos2/*
mkdir -p /run; mount -t tmpfs r /run
# the launcher, cut down to what the start scripts need
cat > $T/launch.sh <<X
#!/bin/sh
export PLATFORM=h700 SDCARD_PATH=$SD COMPAT=1; stamp() { read -r u _ < /proc/uptime; echo "\$u \$1" >> /run/boot-times; }
. $SD/.system/common/launch.sh; mkdir -p "\$LOGS_PATH"
stamp hooks; run_hooks boot.d; stamp hooks-done
run_hooks pre-launch.d; stamp game-hooks-done; [ -s $T/pre ] && echo "0 waited-for-game-hook" >> /run/boot-times
exit 0
X
export PATH=$T/bin:$PATH BOOT_SPEED_DIR=$T/data/boot-speed SD_DIR=$SD B2_DIR=$T/data/baseos2 NEWER_TRIES=$T/data/n TRIES_FILE=$T/data/n RUN_DIR= NEXT_FILE=$T/next SETTLE=1
unset RUN_DIR; echo x > $T/next
sh $T/data/baseos2/frontend-wrap /bin/sh $T/launch.sh
awk -v l="$3" '$2=="hooks"{a=$1} $2=="hooks-done"{printf "%s: start scripts held up the menu for %.2f s\n", l, $1-a}' /run/boot-times
sleep 4; cat /run/boot-times; echo "battery data loaded: $(wc -l < $T/loaded), battery reading started: $(wc -l < $T/reading)"; cat $SD/.userdata/h700/logs/newer-programs.txt
echo "still laid over: $(grep -c "$T/sd/.*run_hooks\|launch.first" /proc/self/mountinfo || true)"; cat $T/data/boot-speed/tries
kill $(pgrep -f "$T/" ) 2>/dev/null || true
