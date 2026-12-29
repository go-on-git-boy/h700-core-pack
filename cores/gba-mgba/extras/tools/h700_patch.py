#!/usr/bin/env python3
"""Makes an existing GBA game run its processor faster in the H700 mGBA core. PolyForm Noncommercial 1.0.0 (../LICENSE.txt).

    python3 h700_patch.py game.gba faster.gba 150      (100 to 200)

It points the ROM's first instruction at a few new ones in empty space, which write
ENABLE and CLOCK and go on to where the game started before. Elsewhere those
writes do nothing. Work on a copy, and keep your save file."""
import struct, sys


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    source, target, percent = sys.argv[1], sys.argv[2], int(sys.argv[3])
    if not 100 <= percent <= 200:
        sys.exit('percent: 100 to 200')
    rom = bytearray(open(source, 'rb').read())
    first = struct.unpack_from('<I', rom, 0)[0]
    if first >> 24 != 0xEA:
        sys.exit('the ROM does not start with a branch; not patched')
    offset = first & 0xFFFFFF
    entry = 0x08000000 + 8 + 4 * (offset - (0x1000000 if offset & 0x800000 else 0))
    # Into the empty space (0xFF) near the end if there is some, else after the ROM
    space = rom.rfind(b'\xff' * 1024)
    if space >= 0:
        at = (space + 512) & ~3
    else:
        rom += bytes(-len(rom) % 4)
        at = len(rom)
        if at + 36 > 0x2000000:
            sys.exit('no room: the ROM is 32 MB and has no empty space')
        rom += bytes(36)
    # r12 and lr are free at the start of a cartridge
    stub = [
        0xE59FC018,  # ldr r12, =0x04FFF7C8   (ENABLE)
        0xE3A0E001,  # mov lr, #1
        0xE1CCE0B0,  # strh lr, [r12]
        0xE3A0E000 | percent,  # mov lr, #percent
        0xE1CCE0B2,  # strh lr, [r12, #2]     (CLOCK)
        0xE59FC004,  # ldr r12, =entry
        0xE12FFF1C,  # bx r12
        0x04FFF7C8,  # not reached: constant
        entry,
    ]
    # the two loads: pc is 8 ahead
    stub[0] = 0xE59FC000 | (7 * 4 - 8)
    stub[5] = 0xE59FC000 | (8 * 4 - 5 * 4 - 8)
    struct.pack_into('<%dI' % len(stub), rom, at, *stub)
    struct.pack_into('<I', rom, 0, 0xEA000000 | (at - 8) // 4)
    open(target, 'wb').write(rom)
    print('%s: clock %d %%, %d bytes written at 0x%X' % (target, percent, len(stub) * 4, at))


main()
