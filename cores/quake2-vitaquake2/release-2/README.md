# Quake II: vitaQuakeII for the H700, release 2

The next version of our [Quake II core](../README.md), from the same original:
[vitaQuakeII](https://github.com/libretro/vitaquake2) by id Software, Rinnegatamante, the libretro team and contributors, at commit
`dcacaf52c22f5bc669dad457f038152fdf277953`, plus [h700.patch](h700.patch). The patch holds all changes, also those of release 1.

**[Download](../../../downloads/h700-quake2-vitaquake2-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC only.** It has not run on a handheld yet. Until it has, [release 1](../README.md) is the tested one.

## What is new

On the handheld, release 1 ran the scene FLIGHT of the [Quake II Engine Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/engines/quake2) at only about 80 % speed.

- **Figures:** the points of all figures are now worked out on two other processor cores, while the main one draws the world.

## Results

By calculation, load of the busiest processor core in four parts of FLIGHT, at 320 x 240, as a share of one core at 1512 MHz. **These numbers are calculated, not measured.** The run on the handheld was heavier than the calculation for release 1.

| Part of FLIGHT, from picture | Release 1 | Release 2 |
|---|---|---|
| 350 | 108 % | **92 %** |
| 450 | 111 % | **96 %** |
| 550 | 105 % | **93 %** |
| 700 | 97 % | **88 %** |

- The two other cores need 10 to 23 % each.
- The file in the download ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,460 pictures and the sound were exactly the same as from release 1.
- The game Quake II itself, its mission packs and the left-handed weapon weren't tried.

As in release 1, the picture starts at 320 x 240, and the mission pack Zaero is left out because of its license.

## Install, build and license

Install it like [release 1](../README.md#install-in-retroarch). It has the same file name and takes its place. Keep the old file, so that you can go back.

`./build.sh` in this folder builds it, result in `out/quake2-release-2/`.

GPL-2.0-or-later ([text](../LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](../THIRD-PARTY-LICENSES.txt).
