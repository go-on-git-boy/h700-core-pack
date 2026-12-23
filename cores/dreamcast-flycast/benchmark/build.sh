#!/bin/bash
# Builds the Fight Test disc into out/Fight Test/. Needs python3 and a compiler for the Dreamcast's processor
# (Debian/Ubuntu: gcc-sh4-linux-gnu).
set -e
cd "$(dirname "$0")"
OUT=$(cd ../../.. && pwd)/out; T=$(mktemp -d); mkdir -p "$OUT"
sh4-linux-gnu-gcc -ml -m4 -O2 -ffreestanding -nostdlib -static -fno-pic -no-pie -fno-builtin -ffast-math -w \
	-Wl,-T,l.ld -Wl,--build-id=none fight.c -o "$T/fight.elf" -lgcc
sh4-linux-gnu-objcopy -O binary "$T/fight.elf" "$T/fight.bin"
python3 make-disc.py "$OUT/Fight Test" "$T/fight.bin" T1
rm -r "$T"
ls -l "$OUT/Fight Test"
