#!/bin/bash
# t8.sh NAME PARTS KEYS n : installs package, n clean starts
cd /tmp/fb/emu; export Q=$PWD/v-$1 ROOTSQ=$PWD/root1.sqfs THR=40000000,3000; mkdir -p $Q
python3 vm.py start card8.img; sleep 5; python3 vm.py push /tmp/fb/pkg/fast-boot/package /run/p >/dev/null
python3 vm.py sh "cd /run/p; sh install.sh \"$2\"; printf '$3' > /data/pad-keys; sync; poweroff" 6 >/dev/null; sleep 3; python3 vm.py stop 2>/dev/null
for i in $(seq 0 $4); do python3 vm.py start card8.img --keep; sleep ${W:-7}; python3 vm.py sh 'cat /run/boot-times; echo; cat /run/pad-log; head -9 /run/screen-log | cut -c1-60; echo 0 > /data/boot-speed/tries; sync; poweroff' 6 | grep -v stty > out/$1-$i; sleep 4; python3 vm.py stop 2>/dev/null; sleep .3; done
for i in $(seq 0 $4); do echo "$i: $(grep -h "prog\|picture:\|right\|picture [1-5] " out/$1-$i | cut -c1-62 | tr '\n' ';')"; done
