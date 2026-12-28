#!/bin/bash
# sleep-lightd against a made-up /proc and module folder
T=$(mktemp -d); mkdir -p $T/proc/{1,77,300,self} $T/m; cd $T
S() { echo "300 (keymon.elf) $1 77 300" > proc/300/stat; }
echo "1 (init) S 0" > proc/1/stat; echo "77 (sh (x) y) S 1" > proc/77/stat; S S
for f in mode level deep; do echo - > m/$f; done
fail=0; is() { [ "$(tr -d '\n' < $1 2>/dev/null)" = "$2" ] && echo "ok   $3" || { echo "FAIL $3: $1 is '$(cat $1 2>/dev/null)' not '$2'"; fail=1; }; }
clean() { for f in mode level deep; do : > m/$f; done; }
clean; qemu-aarch64-static $OLDPWD/sleep-lightd $T/s.txt $T/m $T/nodeep $T/proc & D=$!; sleep .5
is m/mode off "off at the start"; is nodeep sleep-light "no settings yet: breathes all night, deep sleep held back"
clean; S T; sleep 1; is m/mode breathe "asleep: breathes"; is m/level 40 "normal brightness"
clean; S S; sleep .4; is m/mode off "awake: off again"
printf 'look=slow\nbright=low\nlong=steady\n' > s.txt; sleep .8; clean; S T; sleep 1; is m/mode slow "new choice used at the next sleep"; is m/level 12 "low"; is m/deep 1 "steady"; [ ! -e nodeep ] && echo "ok   deep sleep allowed again" || fail=1
clean; S S; sleep .4; printf 'look=off\nlong=same\n' > s.txt; clean; sleep .8; S T; sleep 1; is m/mode off "chosen off: stays off"; [ ! -e nodeep ] && echo "ok   off: deep sleep allowed" || { echo FAIL nodeep; fail=1; }
S S; sleep .4; echo mine > nodeep; printf 'look=flash\nbright=high\nlong=dark\n' > s.txt; sleep .8; clean; S T; sleep 1; is m/mode flash flash; is m/level 100 high; is m/deep 0 dark; is nodeep mine "somebody else's file left alone"
clean; rm -r proc/300; sleep .4; is m/mode off "program gone (switching off): off"
mkdir proc/412; echo "412 (keymon.elf) S 1" > proc/412/stat; sleep 3.5; clean; echo "412 (keymon.elf) T 1" > proc/412/stat; sleep 1; is m/mode flash "found again under a new number"
kill $D; rm -rf $T; exit $fail
