#!/usr/bin/env python3
"""Makes a picture file for the H700 mGBA core. PolyForm Noncommercial 1.0.0 (../LICENSE.txt). Needs Pillow.

    python3 make_tcgx.py pictures/ mygame.tcgx [--screen]

pictures/ holds images named by their number: 1.png, 2.png, ... (0 to 65535).
Each becomes the three small sizes (Active 192x144, Bench 96x72, close-up 200x160)
used by FLAT_ART, BOARD_CARD and the zoomed ART_SHOW. With --screen it also
becomes a full-screen 640x427 picture for ART_SHOW: then give screen-sized images
(the game shows the part of it inside its rectangle).
Put the file beside the ROM as .ext/<ROM name without ending>.tcgx."""
import os, struct, sys
from PIL import Image

SMALL = [(0x10000, 192, 144), (0x20000, 96, 72), (0x30000, 200, 160)]


def rgb565(image):
    out = bytearray()
    for r, g, b in image.getdata():
        out += struct.pack('<H', (r >> 3) << 11 | (g >> 2) << 5 | b >> 3)
    return bytes(out)


def main():
    args = [a for a in sys.argv[1:] if a != '--screen']
    screen = '--screen' in sys.argv
    if len(args) != 2:
        sys.exit(__doc__)
    folder, target = args
    entries = []  # id, format, w, h, data
    for name in os.listdir(folder):
        stem = os.path.splitext(name)[0]
        if not stem.isdigit():
            continue
        number = int(stem)
        if number > 0xFFFF:
            sys.exit(name + ': numbers go up to 65535')
        image = Image.open(os.path.join(folder, name)).convert('RGB')
        if screen:
            entries.append((number, 0, 0, 0, rgb565(image.resize((640, 427), Image.LANCZOS))))
        for add, w, h in SMALL:
            entries.append((number + add, 1, w, h, rgb565(image.resize((w, h), Image.LANCZOS))))
    if not entries:
        sys.exit('no numbered pictures in ' + folder)
    entries.sort()
    offset = 32 + 16 * len(entries)
    index = bytearray()
    for number, kind, w, h, data in entries:
        index += struct.pack('<IIIBBBB', number, offset, len(data), kind, w, h, 0)
        offset += len(data)
    with open(target, 'wb') as out:
        out.write(struct.pack('<4sHHHHII12x', b'TCGX', 1, 640, 427, 0, len(entries), 32))
        out.write(index)
        for entry in entries:
            out.write(entry[4])
    print('%s: %d entries, %d bytes' % (target, len(entries), offset))


main()
