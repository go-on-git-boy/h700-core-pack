# Quake II: vitaQuakeII for the H700

[vitaQuakeII](https://github.com/libretro/vitaquake2) by id Software, Rinnegatamante, the libretro team and contributors, at commit
`dcacaf52c22f5bc669dad457f038152fdf277953`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-quake2-vitaquake2-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

Everything here is for the [Quake II Engine Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/engines/quake2). It shows no check number.

### This version, on an RG35XX SP

It ran at **about 92 % speed. That isn't full speed,** and it is no faster than the version before: 45.7 seconds instead of 42.0.

| Scene | Time, 10.5 seconds are full speed |
|---|---|
| FLIGHT | 12.8 seconds, about 82 % speed |
| RACE | 11.5 seconds |
| CROWD and BATTLE together | 21.4 seconds |

- In FLIGHT the busiest part took 93 % of a processor core, and two others about 14 % each. So the gain that the calculation below shows didn't make the game faster on the handheld.
- The times were taken from pictures of the screen, to about half a second.
- The sound output was running, but nobody has listened to it yet.

### This version, on a computer

It is made for the scene FLIGHT, which is too heavy on the handheld. By calculation, load of the busiest processor core at 320 x 240, as a share of one core at 1512 MHz. **These numbers are calculated, not measured.** The run on the handheld was heavier than the calculation for the version before.

| Part of FLIGHT, from picture | Version before | This version |
|---|---|---|
| 350 | 108 % | **92 %** |
| 450 | 111 % | **96 %** |
| 550 | 105 % | **93 %** |
| 700 | 97 % | **88 %** |

- Two other cores need 10 to 23 % each.
- The file in the download ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,460 pictures and the sound were exactly the same as from the version before.
- The game Quake II itself, its mission packs and the left-handed weapon weren't tried.

### Version before, on an RG35XX SP

It ran at **about 92 % speed. That isn't full speed.** It took 45.7 and 46.0 seconds in two runs instead of 42.0.

| Scene | Time, 10.5 seconds are full speed |
|---|---|
| FLIGHT | about 13 seconds, about 80 % speed |
| RACE | 11.7 seconds |
| CROWD | 10.8 seconds |
| BATTLE | 10.3 seconds |

- In FLIGHT the busiest part took a whole processor core. The times were taken from pictures of the screen, to about half a second.
- The original core wasn't measured there. By calculation it needs 201 % of a processor core in FLIGHT and 93 % in RACE, and the version before 97 and 82 %.

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Lit walls:** drawn eight points at a time, on up to three processor cores, and only where a light changed them.
- **Figures:** the points of all figures are worked out on two other processor cores, while the main one draws the world. Drawing them is faster too.
- **Sky, copy to the screen:** the inner steps are faster.
- **Changed default:** the picture starts at 320 x 240 instead of 960 x 544, which is far too slow on this handheld and larger than its screen. The larger sizes stay in the core options. Small text is less sharp at 320 x 240.
- **Repair:** in NextUI's own player the original core crashed or stayed black. Now it draws with the processor if the player can't name a graphics system. We saw this work in NextUI's player on a computer.
- **Left out: the mission pack Zaero.** The original core has its program built in. Its license (id's Limited Program Source Code License) doesn't allow it in a program under the GPL, so our download doesn't have it. The Reckoning (`xatrix`), Ground Zero (`rogue`) and Capture the Flag (`ctf`) are in it.

## Install in RetroArch

1. Unpack the download.
2. Copy `vitaquake2_h700_libretro.so` to the folder of RetroArch's cores and `vitaquake2_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Quake II (vitaQuakeII for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens files named `pak0.pak`. They have to keep their name and stay in a folder `baseq2`. For the load above, set the core option "Renderer" (`vitaquakeii_renderer`) to software and start the game again. Quake II's own game files aren't included.

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/vitaquake2_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of vitaQuakeII. Please don't report problems with it to them.
