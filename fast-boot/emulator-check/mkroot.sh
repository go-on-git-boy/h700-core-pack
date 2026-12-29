#!/bin/bash
# mkroot.sh NAME [patched] : installed system with software graphics in place of the Mali driver
set -e
cd /tmp/fb/emu; rm -rf root$1; cp -al /tmp/w/root root$1; A=root$1/usr/lib/aarch64-linux-gnu
rm -f $A/libEGL* $A/libGLES* $A/libgbm* $A/libgallium* root$1/usr/lib/gbm/dri_gbm.so
cp -a --remove-destination /tmp/mesa/inst/usr/lib/aarch64-linux-gnu/. $A/
mkdir -p root$1/usr/share/qt; install -m755 init root$1/usr/share/qt/init
if [ -n "$2" ]; then for f in rcS:etc/init.d/rcS frontend-session:usr/sbin/frontend-session nextui-overlay:usr/sbin/nextui-overlay; do rm root$1/${f#*:}; install -m755 $2/${f%%:*} root$1/${f#*:}; done; fi
rm root$1/etc/ld.so.cache; cp /tmp/w/root/etc/ld.so.cache root$1/etc/; qemu-aarch64 root$1/usr/sbin/ldconfig.real -r $PWD/root$1 2>/dev/null || true
mksquashfs root$1 root$1.sqfs -noappend -all-root -comp lz4 -quiet -no-progress
