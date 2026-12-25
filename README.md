# H700 core pack

Emulator cores made faster for handhelds with the **Allwinner H700** chip, such as the Anbernic RG35XX SP.
Each core is the original emulator plus one patch, with a script that builds it.

## Tested

"RG35XX SP" means: played or measured from start to end on that handheld. "PC" means: a whole run on a computer only, never on
the handheld. Nothing here has been tested on another handheld or another firmware.

### Tested on an RG35XX SP

| System and core | Result there | Get it |
|---|---|---|
| **Dreamcast**<br>[Flycast, update 7](cores/dreamcast-flycast/update-7/README.md) | Score 989 of 1000 in version 2 of our benchmark. **Recommended** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dreamcast-flycast-2.zip) |
| **Dreamcast**<br>[Flycast, version before](cores/dreamcast-flycast/README.md) | 99 % speed in Tony Hawk 2 and 98 % in Marvel vs. Capcom 2 with a test build. No slowdown seen in them with this version, but a heavier game (Mat Hoffman's Pro BMX) still slows down | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dreamcast-flycast-1.zip) |
| **Nintendo 64**<br>[Mupen64Plus-Next, release 2](cores/n64-mupen64plus-next/release-2/README.md) | Score 830 of 1000 in version 3 of our benchmark, which is harder than the one below. Its split screen scene is still too heavy (68 % speed). Part of the speed needs our own player. **Recommended** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-n64-mupen64plus-next-2.zip) |
| **Nintendo 64**<br>[Mupen64Plus-Next, release 1](cores/n64-mupen64plus-next/README.md) | Score 639 before, 993 after (1000 is full speed). Part of it needs our own player | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-n64-mupen64plus-next-1.zip) |
| **PlayStation Portable**<br>[PPSSPP, release 2](cores/psp-ppsspp/README.md) | Score 851 of 1000 in version 2 of our benchmark. One of four scenes is still far too heavy (58 % speed) | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-psp-ppsspp-2.zip) |
| **3DO**<br>[Opera, release 2](cores/3do-opera/README.md) | 99 % speed. **No commercial use** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-3do-opera-2.zip) |
| **NEC PC-FX**<br>[Beetle PC-FX, release 1](cores/pcfx-beetle/README.md) | 97 to 99 % speed in every scene | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pcfx-beetle-1.zip) |
| **Arduboy**<br>[Arduous](cores/arduboy-arduous/README.md) | Full speed with at most 22 % of one processor core | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-arduboy-arduous-1.zip) |
| **Commander X16**<br>[x16emu, release 1](cores/x16-x16emu/README.md) | 97 to 100 % speed | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-x16-x16emu-1.zip) |
| **Apple II**<br>[AppleWin](cores/apple2-applewin/README.md) | 98 % speed in version 2 of our benchmark, 99 % in the easier version 1 | [patch and build script only](cores/apple2-applewin/README.md) |
| **BBC Micro**<br>[b2](cores/bbc-b2/README.md) | 100 % speed | [patch and build script only](cores/bbc-b2/README.md) |
| **Atari Jaguar**<br>[Virtual Jaguar, release 2](cores/jaguar-virtualjaguar/release-2/README.md) | 99 % speed. **Recommended** | [patch and build script only](cores/jaguar-virtualjaguar/release-2/README.md) |
| **Atari Jaguar**<br>[Virtual Jaguar, release 1](cores/jaguar-virtualjaguar/README.md) | About 91 % speed, **not full speed** | [patch and build script only](cores/jaguar-virtualjaguar/README.md) |
| **Quake**<br>[TyrQuake](cores/quake-tyrquake/README.md) | About 98 % speed. Starts in NextUI's own player, where the original stops at its start text | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake-tyrquake-1.zip) |
| **Quake II**<br>[vitaQuakeII](cores/quake2-vitaquake2/README.md) | About 92 % speed, **not full speed**. Starts in NextUI's own player, where the original crashes or stays black. Without the mission pack Zaero | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake2-vitaquake2-1.zip) |

### Tested on a PC only

| System and core | Result | Get it |
|---|---|---|
| **Nintendo 64**<br>[Mupen64Plus-Next, release 3](cores/n64-mupen64plus-next/release-3/README.md) | Made for the split screen scene that was still too heavy: 94 drawing orders for half a picture instead of 772. By calculation 88 % of a processor core there instead of 97 % | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-n64-mupen64plus-next-3.zip) |
| **PlayStation Portable**<br>[PPSSPP, release 3](cores/psp-ppsspp/release-3/README.md) | Made for the scene that was still too heavy: 424,752 drawing orders became 8,526. By calculation its drawing part needs 15 % of a processor core there instead of 99 % | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-psp-ppsspp-3.zip) |
| **Quake II**<br>[vitaQuakeII, release 2](cores/quake2-vitaquake2/release-2/README.md) | By calculation 88 to 96 % of a processor core in the heaviest scene instead of 97 to 111 %. Without the mission pack Zaero | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake2-vitaquake2-2.zip) |
| **NEC PC-FX**<br>[Beetle PC-FX, release 2](cores/pcfx-beetle/release-2/README.md) | By calculation 61 to 83 % of a processor core instead of 74 to 92 % | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pcfx-beetle-2.zip) |
| **Commander X16**<br>[x16emu, release 2](cores/x16-x16emu/release-2/README.md) | By calculation 52 to 65 % of a processor core instead of 56 to 88 % | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-x16-x16emu-2.zip) |
| **Uzebox**<br>[Uzem](cores/uzebox-uzem/README.md) | By calculation 34 % of a processor core instead of 148 %, which is too heavy for the handheld | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-uzebox-uzem-1.zip) |
| **MicroW8**<br>[uw8](cores/microw8-uw8/README.md) | By calculation 18 to 35 % of a processor core. The original needs 86 to 108 % in two of the scenes | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-microw8-uw8-1.zip) |
| **P/ECE**<br>[piece-emu](cores/p-ece-piece-emu/README.md) | By calculation 21 to 32 % of a processor core instead of 118 %, which is too heavy for the handheld. Starts in NextUI's own player, where the original crashes | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-p-ece-piece-emu-1.zip) |
| **Philips CD-i**<br>[CDi 2015](cores/cdi-mame2015/README.md) | By calculation 52 to 54 % of a processor core instead of 149 to 152 %, which is too heavy for the handheld. Starts in NextUI's own player, where the original crashes. **No commercial use** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-cdi-mame2015-1.zip) |
| **Dingoo A320**<br>[DingooEmu](cores/dingoo-a320-dingooemu/README.md) | By calculation the slowest pictures need 28 to 41 % of a processor core. The original needs 219 to 389 % for them, which is too heavy for the handheld | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dingoo-a320-dingooemu-1.zip) |
| **Cassette Vision**<br>[PD777](cores/cassette-vision-pd777/README.md) | By calculation 15 to 16 % of a processor core instead of 71 to 78 %. Speed, sound and buttons repaired | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-cassette-vision-pd777-1.zip) |
| **Commodore 128**<br>[VICE x128](cores/c128-vice-x128/README.md) | By calculation 43 to 45 % of a processor core instead of 80 to 82 %. "Restart" repaired | [patch and build script only](cores/c128-vice-x128/README.md) |

## Untested

None at the moment. A finished core that couldn't be run yet would be listed here, and moves up after its first test.

## Benchmark numbers

All from our [Emulator benchmark ROMs](https://github.com/go-on-git-boy/emulator-benchmark-roms). Compare only numbers of the same game and version. Each core's page has the numbers
of every scene.

**Measured on the RG35XX SP** (processor at 1512 MHz, our own system):

| Core | Benchmark | Original core | This core | Load of one processor core |
|---|---|---|---|---|
| Dreamcast, Flycast (first version) | version 1 | not measured | score **993** of 1000, 59.5 pictures a second | 41 % of one and 38 % of another |
| Nintendo 64, Mupen64Plus-Next | versions 1 and 2 (same scenes) | score 639, 18 to 20 pictures a second | score **993**, 29.7 of 30 pictures a second | 52 to 75 % |
| NEC PC-FX, Beetle PC-FX | version 2 | not measured | **97 to 99 %** speed | 57 to 95 % |
| Arduboy, Arduous | version 1 | not measured | **99 %** speed | at most 22 % |
| Commander X16, x16emu | version 1 | not measured | **97 to 100 %** speed | 49 to 99 % |
| Apple II, AppleWin | version 1 | not measured | **99 %** speed | 53 to 55 % |
| Apple II, AppleWin | version 2 | not measured | **98 %** speed | at most 48 % |
| BBC Micro, b2 | version 1 | not measured | **100 %** speed | 51 to 56 % |
| BBC Micro, b2 | version 2 | not measured | **100 %** speed | at most 56 % |
| Atari Jaguar, Virtual Jaguar | version 2 | not measured | **about 91 %** speed | 68 to 99 % |
| Dreamcast, Flycast, update 7 | version 2 | not measured | score **989** of 1000, 29.2 to 30 of 30 pictures a second | not measured |
| Nintendo 64, Mupen64Plus-Next, release 2 | version 3 | not measured | score **830**, 20.2 to 28.4 of 30 pictures a second | 90 to 98 % |
| PlayStation Portable, PPSSPP, release 2 | version 2 | score 995 in the easier version 1 | score **851**, 34.5 to 59.1 of 60 pictures a second | 79 to 89 % |
| 3DO, Opera, release 2 | version 1 | not measured | **99 %** speed | up to 51 % |
| Atari Jaguar, Virtual Jaguar, release 2 | version 2 | not measured | **99 %** speed | up to 89 % |
| Quake, TyrQuake | version 1 | not measured | **about 98 %** speed | up to 99 % |
| Quake II, vitaQuakeII | version 1 | not measured | **about 92 %** speed | up to 100 % |

**Only calculated,** with a model of the handheld's processor. The numbers are shares of one processor core at 1512 MHz, for the busiest core and without the graphics chip.
Above 100 % the handheld can't keep up. Only a run on the handheld shows if a game reaches full speed.

| Core | Benchmark | Before | This release |
|---|---|---|---|
| Quake, TyrQuake | version 1 | 89 to 122 % (the original core, without BATTLE) | 32 to 103 % |
| Quake II, vitaQuakeII | version 1 | 93 to 201 % (the original core, FLIGHT and RACE) | 39 to 97 % (without BATTLE) |
| Quake II, vitaQuakeII, release 2 | version 1 | 97 to 111 % (release 1, only FLIGHT) | 88 to 96 % (only FLIGHT) |
| NEC PC-FX, Beetle PC-FX, release 2 | version 2 | 74 to 92 %, slowest pictures 75 to 105 % (release 1) | 61 to 83 %, slowest pictures 67 to 85 % |
| Commander X16, x16emu, release 2 | version 1 | 56 to 88 %, slowest pictures 58 to 111 % (release 1) | 52 to 65 %, slowest pictures 54 to 83 % |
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
| Nintendo 64, Mupen64Plus-Next, release 2 | version 3 | not calculated | 57 to 91 % |
| Nintendo 64, Mupen64Plus-Next, release 3 | version 3 | 57 to 97 % (release 2, in a newer calculation that gives higher loads) | 54 to 88 % |
| PlayStation Portable, PPSSPP, release 2 | version 2 | not calculated | 66 to 93 % |
| PlayStation Portable, PPSSPP, release 3 | version 2 | not calculated | 65 to 74 %, in a newer calculation that gives higher loads |
| 3DO, Opera, release 2 | version 1 | 32 to 74 %, slowest pictures 32 to 170 % | 29 to 52 %, slowest pictures 30 to 102 % |
| Atari Jaguar, Virtual Jaguar, release 2 | version 2 | 68 to 107 % | 61 to 80 % |

The next numbers come from **an older model, which came out up to about three times too low.** They only show how much less work a core has than the original one.

| Core | Benchmark | Original core | This core |
|---|---|---|---|
| NEC PC-FX, Beetle PC-FX | version 1 | 87 to 100 % | 63 to 77 % |
| Arduboy, Arduous | version 1 | 78 to 161 % | 9 to 17 % |
| Commander X16, x16emu | version 1 | 143 to 266 % | 27 to 65 % |
| Apple II, AppleWin | version 1 | 44 % | 17 % |
| BBC Micro, b2 | version 1 | 94 % | 38 to 43 % |
| Atari Jaguar, Virtual Jaguar | version 1 | 164 to 475 % | 58 to 72 % |

Dreamcast update 7 was measured in another way, see [its page](cores/dreamcast-flycast/update-7/README.md).

## Core information

"Original" is the exact version of the original source that the patch belongs to.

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
| 3DO, Opera | [ad9d717](https://github.com/libretro/opera-libretro) | FreeDO license, no commercial use | not needed for our benchmark | no | 0.4 MB |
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

"Not yet" means that it should work, but nobody has reported it. The released Dreamcast core does start and draw in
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
3DO core and the CD-i core are the exceptions: their licenses forbid every commercial use.**
The build scripts in `scripts/` belong to the source of the cores, so they stay under a license that fits all of them, the
[MIT license](scripts/LICENSE). Our own test programs, such as the Fight Test, are free for any noncommercial use and not for
sale: [PolyForm Noncommercial 1.0.0](cores/dreamcast-flycast/benchmark/LICENSE).

### Bundling with consoles and games

We are happy to see our work come along with a console or a game, also with one that is sold, as long as nobody is charged extra
for our work. What that means for each part:

- **Cores:** each core's own license decides, and we can't change it. The cores under the GPL may be bundled, if the
  license text and the source, with our changes, come along or are offered as the GPL asks. The X16 core (BSD) needs only its
  license text. **The 3DO core and the CD-i core may not be bundled with anything that is sold.** For Apple II, BBC Micro and Jaguar, a core that
  you build contains system programs of others, and we can't allow you to pass those on.
- **Our test programs:** allowed by an [extra permission](cores/dreamcast-flycast/benchmark/BUNDLING.md).

This project isn't connected to Anbernic, Allwinner, Sega, Nintendo, Sony, NEC, Apple, Acorn, Atari, Philips, or the makers of the firmwares and emulators named here.
