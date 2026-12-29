#!/bin/bash
# mkcard.sh OUT.img DATADIR : small main card, DATADIR becomes /data
set -e
cd /tmp/fb/emu; I=$1; D=$2; C=$(mktemp -d /tmp/fb/emu/card.XXXX); N=/tmp/w/root/usr/share/nextui
mkdir -p $C/.system/h700/paks/MinUI.pak $C/.system/common $C/Tools/h700/Settings.pak $C/.userdata/shared/newer-programs/files/bin $C/.userdata/h700/.hooks/boot.d $C/.userdata/h700/logs
cp $N/h700/paks/MinUI.pak/launch.sh $C/.system/h700/paks/MinUI.pak/
touch $C/Tools/h700/Settings.pak/settings.elf
cp -r /tmp/src/nextui/skeleton/SYSTEM/res $C/.system/
cp ${MENU:-/tmp/w/nextui-zf.elf} $C/.userdata/shared/newer-programs/files/bin/nextui.elf
P=$C/.userdata/shared/newer-programs; echo on > $P/state; echo "bin/nextui.elf $(sha256sum $N/h700/bin/nextui.elf | cut -d' ' -f1) $(sha256sum ${MENU:-/tmp/w/nextui-zf.elf}|cut -d' ' -f1)" > $P/list
(cat $N/h700/bin/minarch.elf; echo new) > $P/files/bin/minarch.elf; echo "bin/minarch.elf $(sha256sum $N/h700/bin/minarch.elf | cut -d' ' -f1) $(sha256sum $P/files/bin/minarch.elf|cut -d' ' -f1)" >> $P/list
(cat $N/h700/bin/batmon.elf; echo new) > $P/files/bin/batmon.elf; echo "bin/batmon.elf $(sha256sum $N/h700/bin/batmon.elf | cut -d' ' -f1) $(sha256sum $P/files/bin/batmon.elf|cut -d' ' -f1)" >> $P/list
cp pkg1/hook.orig $C/.userdata/h700/.hooks/boot.d/3-newer-programs.sync.sh
printf '#!/bin/sh\nread -r u _ < /proc/uptime; echo "$u test-hook" >> /run/boot-times\nsync\n' > $C/.userdata/h700/.hooks/boot.d/5-battery.sh
for s in "Game Boy (GB)" "Game Boy Advance (GBA)" "Super Nintendo (SFC)" "Sega Genesis (MD)"; do mkdir -p "$C/Roms/$s"; for i in $(seq 1 60); do echo x > "$C/Roms/$s/Game $i.zip"; done; done
for t in GB GBA SFC MD; do mkdir -p $C/.system/h700/paks/Emus/$t.pak; printf '#!/bin/sh\nread -r u _ < /proc/uptime; echo "$u GAME started: $1" >> /run/boot-times\nsleep 3\n' > $C/.system/h700/paks/Emus/$t.pak/launch.sh; done
rm -f $I $I.6 $I.7; truncate -s 2G $I
sgdisk -a 1 -n 1:2048:+1M -n 2:0:+1M -n 3:0:+1M -n 4:0:+1M -n 5:0:+1M -n 6:0:+128M -n 7:0:0 $I >/dev/null
sec() { sgdisk -i $1 $I | sed -n "s/$2: \([0-9]*\).*/\1/p"; }
truncate -s 128M $I.6; mkfs.ext4 -q -F -d $D $I.6; truncate -s $(($(sec 7 'Partition size')*512)) $I.7; mkfs.vfat -F 32 $I.7 >/dev/null
(cd $C; MTOOLS_SKIP_CHECK=1 mcopy -s -i $I.7 .system .userdata Tools Roms ::/)
dd if=$I.6 of=$I bs=1M seek=$(($(sec 6 'First sector')*512)) oflag=seek_bytes conv=notrunc,sparse status=none
dd if=$I.7 of=$I bs=1M seek=$(($(sec 7 'First sector')*512)) oflag=seek_bytes conv=notrunc,sparse status=none
rm -rf $I.6 $I.7 $C; echo ok
