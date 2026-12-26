# Licenses and bundling

[Back to the main page](README.md)

This pack is free. We make no money with it, and nobody should.

Every core keeps the license of the original emulator, and our changes to it are under the same license. The text is in
each core's folder. Most of them (GPL and BSD) let anyone pass copies on, even for money, and don't allow us to forbid that. **These
cores are the exceptions: their licenses, or the license of a part in them, forbid every commercial use:**

- 3DO (Opera)
- Arcade (FBNeo)
- Genesis, Sega CD, 32X and the other Sega systems in PicoDrive
- Neo Geo CD (NEOCD)
- Philips CD-i (MAME 2015)
- Super Nintendo (Snes9x)
- Arcadia 2001 (AmiArcadia)
- Amstrad CPC (Caprice32), which has a part for noncommercial use only
- Palm (Mu)
- NEC PC-88 (QUASI88), NEC PC-98 (Neko Project II kai) and Sharp X68000 (PX68k), which have parts for noncommercial use only

The build scripts in `scripts/` belong to the source of the cores, so they stay under a license that fits all of them, the
[MIT license](scripts/LICENSE). Our own test programs, such as the Fight Test, are free for any noncommercial use and not for
sale: [PolyForm Noncommercial 1.0.0](cores/dreamcast-flycast/benchmark/LICENSE).

## Bundling with consoles and games

We are happy to see our work come along with a console or a game, also with one that is sold, as long as nobody is charged extra
for our work. **You don't need to ask us:** whoever keeps to the rules below, makers and sellers of handhelds included, already has our permission.
It covers only our own work. The licenses of the emulators have their own rules. What that means for each part:

- **Cores:** each core's own license decides, and we can't change it. The cores under the GPL may be bundled, if the
  license text and the source, with our changes, come along or are offered as the GPL asks. mGBA (MPL) and TIC-80 (a part of it is under the LGPL) ask for the same. The X16 core (BSD) needs only its
  license text. **The cores with "no commercial use" in the list above may not be bundled with anything that is sold.** The cores that you have to
  build yourself contain programs or data of others, and we can't allow you to pass those on.
- **Our test programs:** allowed by an [extra permission](cores/dreamcast-flycast/benchmark/BUNDLING.md).

## Why some cores have no download

A finished core would contain programs or data of others, which we may not pass on. You can build these yourself with the script on their pages.

- **System programs of the makers:** Apple II, BBC Micro, Commodore 64, 128, VIC-20, Plus/4 and PET, Amstrad CPC, Philips P2000T, ZX Spectrum, ZX81,
  Thomson MO and TO, Galaksija, Jaguar, Vectrex.
- **Galaksija** also has no license in its source. **Flashback** (REminiscence) has none in its source either.
- **NEC PC-98 and Sharp X68000:** their parts have licenses that don't all fit together.
- **Arcadia 2001:** start programs of several old computers and consoles, which the emulator also plays.
- **Neo Geo Pocket:** a copy of the console's memory, taken right after its start program ran.
- **MSX:** recorded speech from two commercial cartridges.
- **Amiga:** files of WHDLoad, which may only be passed on as the unchanged original package.
