#!/bin/bash
B=~/w/pkg-test/bin; R=$(mktemp -d); export SD="$R/sd" TMP_DIR=$R/tmp RUN_DIR=$R/run TRIES_FILE=$R/tries NODEEP_FILE=$R/nodeep NEW_MARK=/bin/true MODEL_FILE=$R/model MODULE_DIR=$R/mod SETTLE=1 SHOW=1
L="$SD/Tools/h700/LedControl.pak"; mkdir -p "$L" "$SD/.userdata/h700/logs" "$SD/Tools/h700/Core Updater.pak/bin" $R/tmp $R/fake
echo anbernic,rg35xxsp > $R/model; printf '#!/bin/sh\necho OLD >> %s/ran\n' $R > "$L/launch.sh"; ORIG=$(sha256sum < "$L/launch.sh")
# stand-ins: insmod makes the parameter files, uname names the kernel, the list picks what the test wants
cat > $R/fake/insmod <<X
#!/bin/sh
[ ! -e $R/refuse ] || exit 1
mkdir -p $R/mod/parameters; for f in mode level deep; do echo - > $R/mod/parameters/\$f; done
X
cat > $R/fake/uname <<X
#!/bin/sh
cat $R/kernel
X
cat > $R/fake/killall <<X
#!/bin/sh
kill \$(cat $R/pids 2>/dev/null) 2>/dev/null; rm -f $R/pids
X
cat > "$SD/Tools/h700/Core Updater.pak/bin/minui-list" <<X
#!/bin/bash
while [ \$# -gt 0 ]; do case \$1 in --file) f=\$2 ;; --title) t=\$2 ;; --write-location) w=\$2 ;; esac; shift; done
{ echo "[\$t]"; cat "\$f"; } >> $R/screens
read -r n < $R/picks; sed -i 1d $R/picks; [ -n "\$n" ] && [ "\$n" != back ] || exit 2
grep -m1 "^\$n" "\$f" > "\$w" || { echo "NOT ON SCREEN: \$n" >> $R/screens; exit 1; }
X
chmod +x $R/fake/* "$SD/Tools/h700/Core Updater.pak/bin/minui-list"; echo "7.3.1-baseos2+" > $R/kernel
cp -r ~/w/pkg $R/pkg; cat > $R/pkg/files/sleep-lightd <<X
#!/bin/sh
echo \$\$ >> $R/pids; echo "\$@" > $R/args; exec sleep 100
X
(cd $R/pkg && sha256sum files/* faster-start/* > SHA256SUMS); export PATH=$R/fake:$B:/usr/bin:/bin
bad=0; ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; bad=1; fi; }
I() { dash $R/pkg/install.sh; }
echo 7.3.1-other > $R/kernel; ok "other kernel: refuses" '! I >/dev/null && [ ! -e "$SD/.userdata/shared/sleep-light" ]'; echo "7.3.1-baseos2+" > $R/kernel
echo x >> $R/pkg/files/start.sh; ok "damaged copy: refuses" '! I >/dev/null && [ ! -e "$L/lights.sh" ]'; cp ~/w/pkg/files/start.sh $R/pkg/files/
ok "installs and runs" 'I | grep -q running'; ok "guard back to 0" '[ "$(cat $R/tries)" = 0 ]'
ok "LED Control's starter kept" '[ "$(sha256sum < "$L/lights.sh")" = "$ORIG" ]'
ok "second install keeps it too" 'I >/dev/null; [ "$(sha256sum < "$L/lights.sh")" = "$ORIG" ]'
ok "daemon gets its paths" 'grep -q "sleep-light.txt $R/mod/parameters $R/nodeep" $R/args'
printf 'Lights\nSleep\nLook\nShort\nBright\nHigh\nLong\nDark\nShow\nback\nback\n' > $R/picks; dash "$L/launch.sh"
ok "old LED Control opens" 'grep -q OLD $R/ran'; ok "choices saved" '[ "$(tr "\n" " " < $SD/.userdata/shared/sleep-light.txt)" = "look=flash bright=high long=dark " ]'
ok "shown on the light" '[ "$(cat $R/mod/parameters/mode)" = flash ] && [ "$(cat $R/mod/parameters/level)" = 100 ]'; sleep 1.5; ok "then off again" '[ "$(cat $R/mod/parameters/mode)" = off ]'
ok "every pick was on the screen" '! grep -q "NOT ON" $R/screens'
printf 'Sleep\nLook\nOff\nback\nback\n' > $R/picks; dash "$L/launch.sh"; ok "off saved, rest kept" '[ "$(tr "\n" " " < $SD/.userdata/shared/sleep-light.txt)" = "look=off bright=high long=dark " ]'
cp $R/screens ~/w/pkg-test/screens
S="$SD/.userdata/shared/sleep-light/start.sh"; rm -r $R/mod; touch $R/refuse; ok "driver refused: says so, no endless guard" '! dash $S; grep -q "does not fit" $SD/.userdata/h700/logs/sleep-light.txt && [ "$(cat $R/tries)" = 0 ]'; rm $R/refuse
: > $R/ran; echo x > $R/picks; dash "$L/launch.sh"; ok "no driver: LED Control as before" 'grep -q OLD $R/ran'
echo 2 > $R/tries; rm -f $R/pids; dash $S; ok "after two bad starts: left out once" '[ ! -e $R/pids ] && [ ! -d $R/mod ] && [ "$(cat $R/tries)" = 0 ]'
dash $S; echo sleep-light > $R/nodeep; dash $R/pkg/undo.sh >/dev/null
ok "undo: starter back, nothing left" '[ "$(sha256sum < "$L/launch.sh")" = "$ORIG" ] && [ ! -e "$L/lights.sh" ] && [ ! -e $R/nodeep ] && [ -z "$(find $SD/.userdata -name "*sleep-light*" ! -name "*.txt")" ] && [ "$(cat $R/mod/parameters/mode)" = off ]'
kill $(cat $R/pids 2>/dev/null) 2>/dev/null; rm -rf $R; exit $bad
