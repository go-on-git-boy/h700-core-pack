# broken menu program: three starts
cd /tmp/fb/emu; mkdir -p v-x; export Q=/tmp/fb/emu/v-x ROOTSQ=$PWD/root1.sqfs
python3 vm.py start card1.img; W=1; sleep 12
python3 vm.py sh 'P=/mnt/SDCARD/.userdata/shared/newer-programs; printf "#!/bin/sh\nexit 1\n" > $P/files/bin/nextui.elf; o=$(grep "^bin/nextui" $P/list | cut -d" " -f2); echo "bin/nextui.elf $o $(sha256sum $P/files/bin/nextui.elf | cut -d" " -f1)" > $P/list; rm -f /data/boot-speed/tries; sync; rm -f /data/baseos2/start-tries; sync; echo set' | tail -2
python3 vm.py stop; sleep 1
for n in 1 2 3; do python3 vm.py start card1.img --keep; sleep 13; echo "start $n: $(python3 vm.py sh 'echo "mode $(cat /data/boot-speed/mode) tries $(cat /data/boot-speed/tries) sys $(cat /data/baseos2/start-tries) newer $(cat /data/newer-programs-tries) gov $(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_governor 2>/dev/null)"; grep boot-speed /run/boot-times; pidof nextui.elf; tail -2 /mnt/SDCARD/.userdata/h700/logs/launch.txt; sync' | tail -8)"; python3 vm.py stop; sleep 1; done
