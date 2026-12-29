# Extra features for your own games

[All cores](../../../README.md) · [mGBA core](../README.md)

Our mGBA core for the H700 (RG35XX SP and relatives) gives Game Boy Advance games things a real GBA doesn't have.
A game asks whether they are there and uses them; on real hardware and in other emulators it carries on as before.

| Feature | What a game gets | FEATURES bit | State |
|---|---|---|---|
| Faster processor | 100 to 200 percent; picture and sound keep their speed | 1 | Ran on an RG35XX SP (100, 118, 189 %) |
| Sharp pictures | Full-colour pictures at 640x427 laid into the game's screen | 2 | Ran on an RG35XX SP |
| Stretched picture | A close-up picture stretched into any rectangle | 2 | Computer only |
| Pictures on a turning plane | Sharp pictures on parts of the BG2 rotation/scaling plane | 256 | Ran on an RG35XX SP |
| Pictures on flat screens | Up to 16 small pictures at once | 512 | Computer only |
| Wi-Fi link | Messages between two handhelds on the same network | 16 | Computer only |
| Date and time | The handheld's local date and time | 1024 | Computer only |
| Cartridge clock | The normal GBA real-time clock, switched on by the game | 1024 | Computer only |
| Pictures and speed kept in saved states | | | Computer only |

"Ran on an RG35XX SP" was with an earlier build of this core. "Computer only" means: tested on a computer, including
the ARM build in a simulated processor, **not yet on a handheld**. Not built: streamed music and reading data files.

Other GBA and Game Boy games run as before: seven GBA programs and two Game Boy ones gave the same pictures, sound and
saved states as the pack's earlier build.

## What's here

    include/h700.h          all registers and commands, ready to include
    example/                a small game that uses every feature (five screens), with source
    tools/make_tcgx.py      makes the picture file from your PNGs
    tools/test_pictures.py  draws eight test pictures
    tools/h700_patch.py     gives an existing game a faster processor

Build the example with clang, lld and llvm (`make` in `example/`). Then, for the pictures:

    python3 tools/test_pictures.py pictures
    mkdir .ext
    python3 tools/make_tcgx.py pictures .ext/example.tcgx --screen

Put `example.gba` and the `.ext` folder together in your GBA folder.

A small example in an existing game, as a source patch: [a date and time window](examples/firered-clock/README.md).

## Registers

16-bit registers at 0x04FFF7C0.

| Offset | Name | Use |
|---|---|---|
| +00, +02 | MAGIC | 0x4741, 0x4354 when the extras are there |
| +04 | VERSION | |
| +06 | FEATURES | bits above |
| +08 | ENABLE | 1: CLOCK counts. 1024: switch the cartridge clock on |
| +0A | CLOCK | 100 to 200 |
| +0C | CMD | writing it runs the command |
| +0E | STATUS | 0 none yet, 1 busy, 2 done, 3 failed |
| +10 to +16 | ARG0 to ARG3 | write before CMD |
| +18 to +1E | RESULT0 to RESULT3 | |

Every command answers at once, so read STATUS right after writing CMD.

## Commands

| CMD | Name | Arguments | Result |
|---|---|---|---|
| 1 | ART_SHOW | id, x \| y<<8, w \| h<<8, BG (+12 for stretched) | 3: no such picture |
| 2 | ART_HIDE | | also removes flat pictures |
| 6 | LINK_SEND | address low, address high, words (1-70) | 3: not connected or full |
| 7 | LINK_RECV | address low, high, room in words | R0 words (0 none), R1 1 = other side gone. 3: longer than the room, kept |
| 8 | LINK_HOST | | R0 0 hosting, 1 no network |
| 9 | LINK_JOIN | index in the last list | R0 0 started |
| 10 | LINK_LIST | address low, high, most entries (8) | R0 count; 16-byte names |
| 11 | LINK_STATUS | | R0 0 off, 1 waiting, 2 searching or joining, 3 connected, 4 lost; R1 1 = guest |
| 12 | LINK_CLOSE | | |
| 13 | BOARD_CARD | id, x \| y<<8, w \| h<<8, slot (0-11) \| 2<<8 | w or h 0 empties the slot |
| 14 | BOARD_CLEAR | | |
| 15 | FLAT_ART | id, x \| y<<8, w \| h<<8, slot (0-15) \| BG<<8 (0-3 background, 4-7 sprites of priority 0-3) | w or h 0 empties the slot. 3: not accepted |
| 16 | FLAT_CLEAR | | |
| 17 | CLOCK_READ | | R0 year, R1 month \| day<<8, R2 hour \| minute<<8, R3 second \| weekday<<8 (0 = Sunday) |

Addresses must be in work RAM (EWRAM or IWRAM).

## Pictures

The picture file sits beside the ROM as `.ext/<ROM name>.tcgx`. **The picture features, and the 640-wide output, exist
only when it is there.** The output is 640x427, or 640x480 when the player's screen scaling for the game is set to
Fullscreen (read once, when the game starts), so the player does not have to stretch it again. The 640x480 output is
checked on a computer only, and costs about 10% more processor time there than 640x427. Ids are 0 to 65535.

* **ART_SHOW** (ids as they are): a picture the size of the whole screen (640x427). The rectangle (GBA pixels, 240x160)
  says which part of it shows. Make these with `--screen`.
* **ART_SHOW stretched** (BG + 12): the close-up size (200x160), stretched into the rectangle.
* **FLAT_ART**: a small size scaled into the rectangle. By width: 72 or more the close-up, 48 or more 192x144, else
  96x72. Or force one with bits 4-5 of the slot byte (1: 192x144, 2: 96x72, 3: close-up). Not together with ART_SHOW.
* **BOARD_CARD**: for mode 1 or 2. x, y, w, h are pixels of BG2's 256x256 plane, not of the screen. The picture
  follows the plane as you scale, turn or bend it, and replaces whatever tiles are under it.

A picture shows only where its background is on top (or where that background is see-through with nothing behind it),
so text boxes, sprites and windows stay above, and fades still work. **Draw your own normal art under it**: that is what
shows elsewhere, and for a moment while a picture is read.

**FLAT_ART over sprites** (BG 4 to 7): the picture lies on sprites of priority 0 to 3 instead of a background, for card
tiles made of sprites. It shows where the top pixel is any sprite of that priority, so **the sprite under it must be
opaque**, and give a cursor or label that has to stay on top a lower priority number. It fades with the sprites. A core
without this answers 3 (failed).

After loading a saved state, send ART_SHOW and FLAT_ART again (asking once a second is cheap). Board pictures are kept.

### The file

    32 bytes  "TCGX", u16 1, u16 640, u16 427, u16 0, u32 entry count, u32 offset of the index, 12 zero bytes
    index     16 bytes an entry, sorted by id: u32 id, u32 offset, u32 length, u8 format, u8 width, u8 height, u8 0
    data      RGB565, little endian, row by row

Format 0 is a 640x427 screen picture (width and height 0). Format 1 is a small one, stored under id + 0x10000
(192x144), + 0x20000 (96x72) or + 0x30000 (200x160).

## Put the features in your own game

1. Include `h700.h` and check `h700_found()`.
2. Check the FEATURES bit of what you want to use.
3. Keep the normal drawing and behaviour, and add the extra on top.

```c
if (h700_found()) {
    h700_clock(150);                       /* once a second or once a frame */
    struct h700_date now;
    if ((H700_FEATURES & H700_HAS_DATE) && h700_date(&now)) { /* daily events */ }
    if (H700_FEATURES & H700_HAS_FLAT) h700_flat_art(0, 25, 88, 30, 64, 48, 2);
}
```

**Cartridge clock.** If your game already uses the normal real-time clock, leave bytes 0x080000C4 to 0x080000C9 of the
ROM zero (that is the clock's port), then set ENABLE bit 1024 before the first read. Write 1 to 0x080000C8 before each
read. The time is not written into the save file and the game can't set it.

## An existing game without its source

**Faster processor, no source needed:**

    python3 tools/h700_patch.py game.gba game-fast.gba 150

It writes a few instructions into empty space in the ROM that switch the clock on at the start. Rename your save file
to match the new ROM name, and keep a copy of the old one. Saved states remember the speed; a state made with the
unpatched ROM runs at normal speed until the game is restarted. Tried on a computer with a free homebrew game and two
larger 16 MB and 32 MB games: all started and played with the clock at 150 %.

Not every game gets faster: one that already runs at full speed looks the same.

**Pictures, link and date need the game's cooperation.** The game has to call the commands at the right moment (when a
screen opens, when the picture changes). With source code or a decompilation, add the calls where the screen is drawn.
With only a ROM, you have to find each of those places in the program and add a jump to your own code there; no tool
here does that for you.

## The core

The core is [mGBA](https://github.com/libretro/mgba) at commit `0756cfb071bf1031b60777cfa02efa360a015c32` with
`h700.patch`, then `h700-extras.patch` (MPL-2.0, like mGBA). The header, example and tools here are
[PolyForm Noncommercial 1.0.0](LICENSE.txt).

This isn't a release by the makers of mGBA. Please don't report problems with it to them.
