#!/bin/bash
# s2.sh NAME PARTS CARD2 n : clean starts with a second card; how much the card is asked for before and after the menu starts
cd /tmp/fb/emu; export Q=$PWD/v-$1 ROOTSQ=$PWD/root1.sqfs THR=40000000,3000 CARD2=$PWD/$3; mkdir -p $Q
if [ -z "$KEEPCARD" ]; then python3 vm.py start card8.img; sleep 3; python3 vm.py push /tmp/fb/pkg/fast-boot/package /run/p >/dev/null; sleep ${IW:-22}
python3 vm.py sh "cd /run/p; sh install.sh \"$2\"; rm -f /data/pad-keys; sync; poweroff" 6 | grep -v stty | tail -2; sleep 4; python3 vm.py stop 2>/dev/null; fi
for i in $(seq 1 $4); do python3 vm.py start card8.img --keep; sleep 1
python3 vm.py sh 'while [ ! -e /sys/block/mmcblk1/stat ]; do sleep 0.01; done; ( while [ ! -e /run/menu-up ]; do read -r u _ < /proc/uptime; read -r r _ s _ < /sys/block/mmcblk1/stat; echo "$u $r $((s/2))"; sleep 0.03; done > /run/s2 ) & ' 5 >/dev/null
sleep ${W:-22}; python3 vm.py sh 'grep "ahead\|second\|menu: prog\|buttons\|first pic\|boot-speed" /run/boot-times; t=$(sed -n "s/ menu: program loaded//p" /run/boot-times); awk -v t=$t "\$1<t{a=\$0} {b=\$0} END{print \"S2 before menu:\", a, \"| at the picture:\", b}" /run/s2; ls /mnt/SDCARD/Roms/.card2 | wc -l; ls -la /data/boot-speed/second*; echo 0 > /data/boot-speed/tries; sync; poweroff' 8 | grep -v "stty\|^>" > out/$1-$i; sleep 3; python3 vm.py stop 2>/dev/null; sleep .3; echo "== $i"; cat out/$1-$i; done
