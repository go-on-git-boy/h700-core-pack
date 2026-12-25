# H700 core pack

**Total: 26 cores** (16 tested on an RG35XX SP, 10 on a PC only)

**[ZIP builder](https://go-on-git-boy.github.io/h700-core-pack/)**: pick the cores and benchmark ROMs you want and get them in one ZIP.

Emulator cores made faster for handhelds with the **Allwinner H700** chip, such as the Anbernic RG35XX SP.
Each core is the original emulator plus one patch, with a script that builds it. Only gpSP needs no patch.

<!-- scores -->
**[Scores](SCORES.md)**: every core graded out of 100, before our changes, after them, and after them on the RG35XX SP. On average the 24 cores with both numbers went from 50 to 78. The best one on the handheld is the Arduboy core with 91.
<!-- /scores -->

## Tested

"RG35XX SP" means: played or measured from start to end on that handheld. "PC" means: a whole run on a computer only, never on
the handheld. Nothing here has been tested on another handheld or another firmware.
Each core is here once, in its newest version. The Game Boy Advance has two different emulators.

### Tested on an RG35XX SP

| System and core | Result there | Get it |
|---|---|---|
| **Dreamcast**<br>[Flycast](cores/dreamcast-flycast/README.md) | Score 989 of 1000 in version 2 of our benchmark. With the version before, no slowdown was seen in Tony Hawk 2 and Marvel vs. Capcom 2, but a heavier game (Mat Hoffman's Pro BMX) slowed down | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dreamcast-flycast-2.zip) |
| **PlayStation Portable**<br>[PPSSPP](cores/psp-ppsspp/README.md) | Score 983 of 1000 in version 2 of our benchmark, 98 to 99 % speed in every scene | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-psp-ppsspp-3.zip) |
| **3DO**<br>[Opera](cores/3do-opera/README.md) | 99 % speed. **No commercial use** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-3do-opera-2.zip) |
| **NEC PC-FX**<br>[Beetle PC-FX](cores/pcfx-beetle/README.md) | 98 % speed | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pcfx-beetle-2.zip) |
| **Philips CD-i**<br>[CDi 2015](cores/cdi-mame2015/README.md) | 98 % speed with at most 61 % of one processor core. By calculation the original is too heavy for the handheld. Starts in NextUI's own player, where the original crashes. **No commercial use** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-cdi-mame2015-1.zip) |
| **Arduboy**<br>[Arduous](cores/arduboy-arduous/README.md) | Full speed with at most 22 % of one processor core | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-arduboy-arduous-1.zip) |
| **Uzebox**<br>[Uzem](cores/uzebox-uzem/README.md) | Full speed with at most 47 % of one processor core. By calculation the original is too heavy for the handheld | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-uzebox-uzem-1.zip) |
| **Commander X16**<br>[x16emu](cores/x16-x16emu/README.md) | 98 % speed | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-x16-x16emu-2.zip) |
| **Commodore 128**<br>[VICE x128](cores/c128-vice-x128/README.md) | Full speed with at most 53 % of one processor core. "Restart" repaired | [patch and build script only](cores/c128-vice-x128/README.md) |
| **Apple II**<br>[AppleWin](cores/apple2-applewin/README.md) | 98 % speed in version 2 of our benchmark, 99 % in the easier version 1 | [patch and build script only](cores/apple2-applewin/README.md) |
| **BBC Micro**<br>[b2](cores/bbc-b2/README.md) | 100 % speed | [patch and build script only](cores/bbc-b2/README.md) |
| **Atari Jaguar**<br>[Virtual Jaguar](cores/jaguar-virtualjaguar/README.md) | 99 % speed | [patch and build script only](cores/jaguar-virtualjaguar/README.md) |
| **MicroW8**<br>[uw8](cores/microw8-uw8/README.md) | Full speed with at most 74 % of one processor core in version 2 of our benchmark. By calculation the original is too heavy already in version 1 | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-microw8-uw8-1.zip) |
| **P/ECE**<br>[piece-emu](cores/p-ece-piece-emu/README.md) | Full speed with at most 24 % of one processor core. By calculation the original is too heavy for the handheld. Starts in NextUI's own player, where the original crashes | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-p-ece-piece-emu-1.zip) |
| **Dingoo A320**<br>[DingooEmu](cores/dingoo-a320-dingooemu/README.md) | Full speed with at most 30 % of one processor core. By calculation the original is too heavy for the handheld | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dingoo-a320-dingooemu-1.zip) |
| **Cassette Vision**<br>[PD777](cores/cassette-vision-pd777/README.md) | Full speed with at most 21 % of one processor core. Speed, sound and buttons repaired | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-cassette-vision-pd777-1.zip) |

### Tested on a PC only

The versions before of these cores ran on the RG35XX SP, except for the Super Nintendo, the Game Boy Advance, the Neo Geo CD and TIC-80, which are new here. The newest ones haven't yet.

| System and core | Result | Get it |
|---|---|---|
| **Nintendo 64**<br>[Mupen64Plus-Next](cores/n64-mupen64plus-next/README.md) | Version before, on the RG35XX SP: score 977 of 1000 in version 3 of our benchmark, 94 to 99 % speed. This one has a shorter program for the graphics chip, how much faster it gets isn't known yet. Uses two processor cores. Part of the speed needs our own player | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-n64-mupen64plus-next-5.zip) |
| **Quake**<br>[TyrQuake](cores/quake-tyrquake/README.md) | Version before, on the RG35XX SP: about 98 % speed. This one uses two processor cores and needs 78 % of the busiest one in the heaviest scene instead of 106 %, by calculation. Starts in NextUI's own player, where the original stops at its start text | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake-tyrquake-2.zip) |
| **Quake II**<br>[vitaQuakeII](cores/quake2-vitaquake2/README.md) | Version before, on the RG35XX SP: about 92 % speed. This one shares the drawing between three processor cores and needs 64 to 68 % of the busiest one in the heaviest scene instead of 91 to 96 %, by calculation. Starts in NextUI's own player, where the original crashes or stays black. Without the mission pack Zaero | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake2-vitaquake2-3.zip) |
| **Doom**<br>[PrBoom](cores/doom-prboom/README.md) | Version before, on the RG35XX SP: 94 % speed in version 2 of our benchmark, the usual core 65 %. This one uses up to four processor cores and needs 85 % of the busiest one in the heaviest scene instead of 107 %, by calculation. Saved states repaired | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-doom-prboom-2.zip) |
| **PICO-8**<br>[FAKE-08](cores/pico8-fake08/README.md) | Version before, on the RG35XX SP: 98 % speed in version 2 of our benchmark, the usual core 76 %. This one is as fast by calculation. New: saved states bring the game back, which they never do in the usual core | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pico8-fake08-2.zip) |
| **TIC-80**<br>[TIC-80](cores/tic80-tic80/README.md) | Needs 46 to 56 % of a processor core in our benchmark instead of 73 to 116 %, by calculation. So the usual core should be too slow for two of the four scenes, and this one fast enough for all. The gain is for games in Lua, Moonscript and Fennel | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-tic80-tic80-1.zip) |
| **Super Nintendo**<br>[Snes9x](cores/snes-snes9x/README.md) | For games with the Super FX chip: needs 26 to 58 % of a processor core in our benchmark instead of 26 to 74 %, by calculation. The usual core already runs it at about full speed on the RG35XX SP, so this one only leaves more room. **No commercial use** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-snes-snes9x-1.zip) |
| **Game Boy Advance**<br>[gpSP](cores/gba-gpsp/README.md) | gpSP's own translator to ARM code switched on, the source is unchanged. Needs 5 to 12 % of a processor core in our benchmark, by calculation, libretro's own arm64 build without the translator 29 to 35 %. Both are fast enough, so this one only leaves more room. **A gpSP that comes with a firmware can already have the translator**, as on our RG35XX SP. Then this one brings nothing new | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gba-gpsp-1.zip) |
| **Game Boy Advance**, also Game Boy and Game Boy Color<br>[mGBA](cores/gba-mgba/README.md) | The more exact of the two emulators, gpSP is the lighter one. Needs 24 to 40 % of a processor core in our benchmark instead of 30 to 54 %, by calculation. The usual core is fast enough too, so this one only leaves more room | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gba-mgba-1.zip) |
| **Neo Geo CD**<br>[NeoCD](cores/neo-geo-cd-neocd/README.md) | Needs 20 to 23 % of a processor core in our benchmark instead of 27 to 84 %, by calculation. The usual core should be fast enough there too, so this one leaves more room, most of all for games that change sprites on every line. **No commercial use** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-neo-geo-cd-neocd-1.zip) |

## Untested

None at the moment. A finished core that couldn't be run yet would be listed here, and moves up after its first test.

## Benchmark numbers

All from our [Emulator benchmark ROMs](https://github.com/go-on-git-boy/emulator-benchmark-roms). Compare only numbers of the same game and version. Each core's page has the numbers
of every scene.

**Measured on the RG35XX SP** (processor at 1512 MHz, our own system). "Version before" and "first version" are older than the version in the download:

| Core | Benchmark | Original core | Our core | Load of one processor core |
|---|---|---|---|---|
| Nintendo 64, Mupen64Plus-Next (first version) | versions 1 and 2 (same scenes) | score 639, 18 to 20 pictures a second | score **993**, 29.7 of 30 pictures a second | 52 to 75 % |
| NEC PC-FX, Beetle PC-FX (version before) | version 2 | not measured | **97 to 99 %** speed | 57 to 95 % |
| Arduboy, Arduous | version 1 | not measured | **99 %** speed | at most 22 % |
| Commander X16, x16emu (version before) | version 1 | not measured | **97 to 100 %** speed | 49 to 99 % |
| Apple II, AppleWin | version 1 | not measured | **99 %** speed | 53 to 55 % |
| Apple II, AppleWin | version 2 | not measured | **98 %** speed | at most 48 % |
| BBC Micro, b2 | version 1 | not measured | **100 %** speed | 51 to 56 % |
| BBC Micro, b2 | version 2 | not measured | **100 %** speed | at most 56 % |
| Dreamcast, Flycast | version 2 | not measured | score **989** of 1000, 29.2 to 30 of 30 pictures a second | not measured |
| PlayStation Portable, PPSSPP (version before) | version 2 | score 995 in the easier version 1 | score **851**, 34.5 to 59.1 of 60 pictures a second | 79 to 89 % |
| 3DO, Opera | version 1 | not measured | **99 %** speed | up to 51 % |
| Atari Jaguar, Virtual Jaguar | version 2 | not measured | **99 %** speed | up to 89 % |
| Quake, TyrQuake (version before) | version 1 | not measured | **about 98 %** speed | up to 99 % |
| Doom, PrBoom (version before) | version 2 | 65 % speed (the usual core, an older version) | **94 %** speed | up to 99 % |
| PICO-8, FAKE-08 (version before) | version 2 | 76 % speed (the usual core, an older version) | **98 %** speed | up to 47 % |
| Nintendo 64, Mupen64Plus-Next (version before) | version 3 | not measured | score **977**, 94 to 99 % speed | up to 82 % |
| PlayStation Portable, PPSSPP | version 2 | score 995 in the easier version 1 | score **983**, 98 to 99 % speed | up to 98 % |
| Quake II, vitaQuakeII (version before) | version 1 | not measured | **about 92 %** speed | 93 to 100 % |
| NEC PC-FX, Beetle PC-FX | version 2 | not measured | **98 %** speed | up to 89 % |
| Commander X16, x16emu | version 1 | not measured | **98 %** speed | up to 79 % |
| Philips CD-i, CDi 2015 | version 1 | not measured | **98 %** speed | up to 61 % |
| Commodore 128, VICE x128 | version 1 | full speed, up to 92 % load | **full** speed | up to 53 % |
| Commodore 128, VICE x128 | version 2 | not measured | **99 %** speed | up to 53 % |
| Uzebox, Uzem | version 1 | not measured | **98 %** speed | up to 47 % |
| MicroW8, uw8 | version 1 | not measured | **99 %** speed | up to 33 % |
| MicroW8, uw8 | version 2 | not measured | **99 %** speed | up to 74 % |
| Dingoo A320, DingooEmu | version 2 | not measured | **99 %** speed | up to 30 % |
| P/ECE, piece-emu | version 2 | not measured | **99 %** speed | up to 24 % |
| Cassette Vision, PD777 | version 1 | not measured | **99 %** speed | up to 21 % |

**Only calculated,** with a model of the handheld's processor. The numbers are shares of one processor core at 1512 MHz, for the busiest core and without the graphics chip.
Above 100 % the handheld can't keep up. Only a run on the handheld shows if a game reaches full speed.

| Core | Benchmark | Before | This version |
|---|---|---|---|
| Quake, TyrQuake | version 1 | 89 to 122 % (the original core), 78 to 106 % (version before), only FLIGHT and RACE | 50 to 78 % (only FLIGHT and RACE), and 33 to 46 % of another core |
| Quake II, vitaQuakeII | version 1 | 201 % (the original core), 91 to 96 % (version before), only FLIGHT | 64 to 68 % (only FLIGHT), and 17 to 31 % of two other cores |
| NEC PC-FX, Beetle PC-FX | version 2 | 74 to 92 %, slowest pictures 75 to 105 % (version before) | 61 to 83 %, slowest pictures 67 to 85 % |
| Commander X16, x16emu | version 1 | 56 to 88 %, slowest pictures 58 to 111 % (version before) | 52 to 65 %, slowest pictures 54 to 83 % |
| Uzebox, Uzem | version 1 | 148 % | 34 % |
| MicroW8, uw8 | version 1 | 86 to 108 % (the original core, in two scenes) | 18 to 35 % |
| MicroW8, uw8 | version 2 | not calculated, too heavy | 43 to 74 %, slowest picture 94 % |
| P/ECE, piece-emu | version 2 | 118 % | 21 to 32 % |
| Philips CD-i, CDi 2015 | version 1 | 149 to 152 % | 52 to 54 % |
| Dingoo A320, DingooEmu | version 1 | 58 to 88 %, slowest pictures 219 to 389 % (the original core, FLIGHT and RACE) | 11 to 15 %, slowest pictures 28 to 41 % |
| Dingoo A320, DingooEmu | version 2 | not calculated | 19 to 26 %, slowest picture 38 % |
| Cassette Vision, PD777 | version 1 | 71 to 78 % | 15 to 16 % |
| Commodore 128, VICE x128 | version 1 | 80 to 82 % | 43 to 45 % |
| Commodore 128, VICE x128 | version 2 | about 80 % | 45 %, slowest picture 55 % |
| Nintendo 64, Mupen64Plus-Next | version 3 | 54 to 88 % (release 3) | 41 to 63 %, and 14 to 24 % of another core |
| Doom, PrBoom | version 2 | 106 to 207 % (the original core), 71 to 107 % (version before), only FLIGHT and RACE | 53 to 85 % (only FLIGHT and RACE), and 7 to 18 % of three other cores |
| PICO-8, FAKE-08 | version 2 | 41 to 73 % (the original core, at three places) | 20 to 33 % |
| TIC-80 | version 2 | 73 to 116 %, slowest pictures 84 to 140 % (the usual core) | 46 to 56 %, slowest pictures 50 to 67 % |
| PlayStation Portable, PPSSPP | version 2 | 86 to 99 % (without the new option, only WORLD) | 65 to 74 % |
| Super Nintendo, Snes9x | version 2 | 26 to 74 % (the original core) | 26 to 58 % |
| Game Boy Advance, gpSP | version 2 | 29 to 35 %, slowest pictures 30 to 85 % (libretro's build without the translator) | 5 to 12 %, slowest pictures 6 to 12 % |
| Game Boy Advance, mGBA | version 2 | 30 to 54 % (the original core) | 24 to 40 % |
| Neo Geo CD, NeoCD | version 2 | 27 to 84 % (the usual core, at four places) | 20 to 23 % |
| 3DO, Opera | version 1 | 32 to 74 %, slowest pictures 32 to 170 % | 29 to 52 %, slowest pictures 30 to 102 % |
| Atari Jaguar, Virtual Jaguar | version 2 | 68 to 107 % (version before) | 61 to 80 % |

The next numbers come from **an older model, which came out up to about three times too low.** They only show how much less work a core has than the original one.

| Core | Benchmark | Original core | Our first version |
|---|---|---|---|
| NEC PC-FX, Beetle PC-FX | version 1 | 87 to 100 % | 63 to 77 % |
| Arduboy, Arduous | version 1 | 78 to 161 % | 9 to 17 % |
| Commander X16, x16emu | version 1 | 143 to 266 % | 27 to 65 % |
| Apple II, AppleWin | version 1 | 44 % | 17 % |
| BBC Micro, b2 | version 1 | 94 % | 38 to 43 % |
| Atari Jaguar, Virtual Jaguar | version 1 | 164 to 475 % | 58 to 72 % |

The Dreamcast core was measured in another way, see [its page](cores/dreamcast-flycast/README.md).

## Core information

"Original" is the exact version of the original source that the core is built from.

| Core | Original | License | BIOS | Needs OpenGL ES | Download |
|---|---|---|---|---|---|
| Dreamcast, Flycast | [6c97987](https://github.com/flyinghead/flycast) | GPL-2.0 | not needed | 3 | 4.4 MB |
| Nintendo 64, Mupen64Plus-Next | [8623e49](https://github.com/libretro/mupen64plus-libretro-nx) | GPL-2.0-or-later | not needed | 3 | 1.6 MB |
| NEC PC-FX, Beetle PC-FX | [c1650ba](https://github.com/libretro/beetle-pcfx-libretro) | GPL-2.0-or-later | `pcfx.rom` | no | 0.6 MB |
| Arduboy, Arduous | [831b83e](https://github.com/libretro/arduous) | GPL-3.0 | not needed | no | 0.2 MB |
| Commander X16, x16emu | [9b49298](https://github.com/WizzardSK/x16emu-libretro) | BSD-2-Clause | `rom.bin` | no | 0.3 MB |
| Apple II, AppleWin | [21727fe](https://github.com/audetto/AppleWin) | GPL-2.0-or-later | inside | no | build it yourself |
| BBC Micro, b2 | [13a9eb9](https://github.com/zoltanvb/b2-libretro) | GPL-3.0 | inside | no | build it yourself |
| Atari Jaguar, Virtual Jaguar | [972d654](https://github.com/libretro/virtualjaguar-libretro) | GPL-3.0 | inside | no | build it yourself |
| Game Boy Advance, gpSP | [b14830e](https://github.com/libretro/gpsp) | GPL-2.0 | not needed | no | 0.3 MB |
| Game Boy Advance, mGBA | [0756cfb](https://github.com/libretro/mgba) | MPL-2.0 | not needed | no | 0.5 MB |
| Super Nintendo, Snes9x | [af870e0](https://github.com/libretro/snes9x) | Snes9x license, no commercial use | not needed | no | 1.2 MB |
| Neo Geo CD, NeoCD | [b1e04c7](https://github.com/libretro/neocd_libretro) | LGPL-3.0, one part for noncommercial use only | not needed | no | 0.7 MB |
| TIC-80 | [ae1195a](https://github.com/nesbox/TIC-80) | MIT, parts under other free licenses | not needed | no | 2.3 MB |
| 3DO, Opera | [ad9d717](https://github.com/libretro/opera-libretro) | FreeDO license, no commercial use | not needed for our benchmark | no | 0.4 MB |
| Doom, PrBoom | [c444e6e](https://github.com/libretro/libretro-prboom) | GPL-2.0-or-later | not needed, but the free file `prboom.wad` | no | 1.6 MB |
| PICO-8, FAKE-08 | [814991a](https://github.com/jtothebell/fake-08) | MIT, a small part CC BY-SA 3.0 | not needed | no | 0.6 MB |
| Quake, TyrQuake | [cb8e54f](https://github.com/libretro/tyrquake) | GPL-2.0-or-later | not needed | no | 0.7 MB |
| Quake II, vitaQuakeII | [dcacaf5](https://github.com/libretro/vitaquake2) | GPL-2.0-or-later | not needed | no | 1.6 MB |
| Uzebox, Uzem | [d991ee9](https://github.com/libretro/libretro-uzem) | MIT | not needed | no | 0.1 MB |
| MicroW8, uw8 | [1a64f4b](https://github.com/libretro/uw8-libretro) | Unlicense, parts MIT and Apache-2.0 | not needed | no | 0.2 MB |
| P/ECE, piece-emu | [7396eaf](https://github.com/autch/piece-emu) | MIT | not needed | no | 0.2 MB |
| Philips CD-i, CDi 2015 | [7adbf44](https://github.com/libretro/mame2015-libretro) | MAME license, no commercial use | `cdimono1.zip`, not needed for our benchmark | no | 1.5 MB |
| Dingoo A320, DingooEmu | [c0b994f](https://github.com/AloysHF/DingooEmu) | BSD-3-Clause | not needed | no | 1.4 MB |
| Cassette Vision, PD777 | [27a1daa](https://github.com/W88DodPECuThLOl/PD777) | MIT | not needed | no | 0.2 MB |
| Commodore 128, VICE x128 | [cd72607](https://github.com/libretro/vice-libretro) | GPL-2.0-or-later | inside | no | build it yourself |
| PlayStation Portable, PPSSPP | [facf1f4](https://github.com/hrydgard/ppsspp) | GPL-2.0-or-later, with a part under GPL-3.0-or-later (libkirk) | not needed, but PPSSPP's data files | 2 or 3 | 8.2 MB |

---

Most results come from our [Emulator benchmark ROMs](https://github.com/go-on-git-boy/emulator-benchmark-roms), free test games that play
the same on every run. **No games and no BIOS files are included**, and you can't get them here. Apple II, BBC Micro, Commodore 128
and Jaguar have no finished core here, because it would contain system programs of Apple, Acorn, Commodore and Atari. Check sums of the downloads:
[SHA256SUMS.txt](downloads/SHA256SUMS.txt).

[<img src="cores/dreamcast-flycast/benchmark/fight-test.png" width="640" alt="Two pictures of the Fight Test, the test program for the Dreamcast core">](cores/dreamcast-flycast/README.md)

The Fight Test, our own test program for the Dreamcast core. It is not a game.

## Which handhelds

These Anbernic handhelds have this chip: RG28XX, RG34XX, RG34XXSP, RG35XX Plus, RG35XX H, RG35XX SP, RG35XX 2024, RG35XX Pro,
RG40XX H, RG40XX V, RG CubeXX and RG SP. So far, only the **RG35XX SP** has been tested.
The original RG35XX of 2022 has another chip and can't use these cores.

## Which firmwares

The cores are ordinary 64-bit libretro cores. They need glibc 2.27 or newer and, for Dreamcast, Nintendo 64 and PSP, OpenGL ES 3 through
the program that runs them.

| Firmware | Runs the cores with | Tested on a handheld |
|---|---|---|
| Our own system: [BaseOS 2](https://github.com/pvaibhav/BaseOS/tree/feature/mainline-kernel) and a changed NextUI (not released) | NextUI's player, changed so that cores can use the graphics chip | Yes |
| Knulli | RetroArch | Not yet |
| muOS | RetroArch | Not yet |
| ROCKNIX | RetroArch | Not yet |
| NextUI for H700 | Its own player can't run 3D cores. [minarch-gl](https://github.com/zhangmq/minarch-gl) adds that | Not yet |

"Not yet" means that it should work, but nobody has reported it. The first version of our Dreamcast core did start and draw in
RetroArch 1.22.2 on a simulated 64-bit ARM computer. The speed can differ between firmwares, because most of them use
another graphics driver than ours. If you try one, please [open an issue](../../issues) with the handheld, the firmware and
how it runs.

## Build

On Debian or Ubuntu:

```sh
sudo apt install git make cmake ninja-build xxd python3-venv binutils-aarch64-linux-gnu libgles-dev libegl-dev
./cores/dreamcast-flycast/build.sh     # or another core's folder, result in out/
```

The Dingoo A320 core also needs [rustup](https://rustup.rs).

The scripts download the compiler and the exact version of the original source.

## Licenses

This pack is free. We make no money with it, and nobody should.

Every core keeps the license of the original emulator, and our changes to it are under the same license. The text is in
each core's folder. Most of them (GPL and BSD) let anyone pass copies on, even for money, and don't allow us to forbid that. **The
3DO core, the CD-i core, the Super Nintendo core and the Neo Geo CD core are the exceptions: their licenses, or the license of a part in them, forbid every commercial use.**
The build scripts in `scripts/` belong to the source of the cores, so they stay under a license that fits all of them, the
[MIT license](scripts/LICENSE). Our own test programs, such as the Fight Test, are free for any noncommercial use and not for
sale: [PolyForm Noncommercial 1.0.0](cores/dreamcast-flycast/benchmark/LICENSE).

### Bundling with consoles and games

We are happy to see our work come along with a console or a game, also with one that is sold, as long as nobody is charged extra
for our work. What that means for each part:

- **Cores:** each core's own license decides, and we can't change it. The cores under the GPL may be bundled, if the
  license text and the source, with our changes, come along or are offered as the GPL asks. mGBA (MPL) and TIC-80 (a part of it is under the LGPL) ask for the same. The X16 core (BSD) needs only its
  license text. **The 3DO core, the CD-i core, the Super Nintendo core and the Neo Geo CD core may not be bundled with anything that is sold.** For Apple II, BBC Micro and Jaguar, a core that
  you build contains system programs of others, and we can't allow you to pass those on.
- **Our test programs:** allowed by an [extra permission](cores/dreamcast-flycast/benchmark/BUNDLING.md).

This project isn't connected to Anbernic, Allwinner, Sega, Nintendo, Sony, NEC, Apple, Acorn, Atari, Philips, SNK, Lexaloffle, or the makers of the firmwares and emulators named here.
