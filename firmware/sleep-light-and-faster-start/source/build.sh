#!/bin/sh
# build.sh KERNEL_SOURCE : needs only gcc for aarch64 and the kernel's nolibc
N=$1/tools/include/nolibc
aarch64-linux-gnu-gcc -Os -s -static -nostdlib -nostartfiles -fno-asynchronous-unwind-tables -fno-stack-protector -Wall -Wl,-z,max-page-size=4096,-z,noseparate-code,--build-id=none -include $N/nolibc.h -I $N sleep-lightd.c -o sleep-lightd -lgcc
