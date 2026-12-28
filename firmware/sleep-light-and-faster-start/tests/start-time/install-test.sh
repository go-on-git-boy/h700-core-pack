#!/bin/bash
# faster-start/install.sh and undo.sh in a folder. install-test.sh PACKAGE FIXED-WRAP HOOK
R=$(mktemp -d); export BOOT_SPEED_DIR=$R/bs B2_DIR=$R/b2; P=$1 WR=$2 HK=$3; bad=0; ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; bad=1; fi; }
I() { dash $P/faster-start/install.sh; }; U() { dash $P/faster-start/undo.sh; }; all() { cat $R/bs/{hook.first.zb,mode} $R/b2/frontend-wrap | sha256sum; }
ok "no package 1: refuses" '! I >/dev/null && [ ! -e $R/bs ]'
mkdir $R/bs $R/b2; cp $WR $R/b2/frontend-wrap; cp $HK $R/bs/hook.first.zb; : > $R/bs/launch.first.sh; echo off > $R/bs/mode; echo 2 > $R/bs/tries; A=$(all)
echo x >> $R/bs/hook.first.zb; ok "other hook: refuses" '! I >/dev/null && cmp -s $WR $R/b2/frontend-wrap'; cp $HK $R/bs/hook.first.zb
ok "installs, switched on again" 'I | grep -q "is in" && [ "$(cat $R/bs/mode $R/bs/tries | tr "\n" " ")" = "first 0 " ] && cmp -s $P/faster-start/frontend-wrap $R/b2/frontend-wrap && [ -x $R/b2/frontend-wrap ]'
ok "second install keeps the way back" 'I >/dev/null; cmp -s $WR $R/bs/before-faster-start/frontend-wrap'
ok "undo: all as before" 'U >/dev/null; [ "$(all)" = "$A" ] && [ ! -e $R/bs/before-faster-start ]'; ok "undo twice: harmless" 'U >/dev/null; [ "$(all)" = "$A" ]'
sed -i 's/^go() {$/nowait() {\n:\n}\ngo() {/' $R/b2/frontend-wrap; ok "newer wrap: refuses" '! I >/dev/null'
rm -rf $R; exit $bad
