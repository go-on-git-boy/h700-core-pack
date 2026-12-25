# NEC PC-FX: Beetle PC-FX for the H700, release 2

The next version of our [PC-FX core](../README.md), from the same original:
[Beetle PC-FX](https://github.com/libretro/beetle-pcfx-libretro) by the Mednafen team and the libretro contributors, at commit
`c1650bad5fbdcc3c3ccd45e29e3983e1ccf16cff`, plus [h700.patch](h700.patch). The patch holds all changes, also those of release 1.

**[Download](../../../downloads/h700-pcfx-beetle-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC only.** It has not run on a handheld yet. Until it has, [release 1](../README.md) is the tested one.

## What is new

- **Sound:** the last step, the filter down to 44.1 kHz, is shared with two other processor cores.
- **Picture memory:** while a game writes a picture into the memory of the graphics chip KING, the other chips no longer catch up after every small piece, only when something is due.

## Results

By calculation, load of the busiest processor core in the [PC-FX Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/pcfx), version 2, as a share of one core at 1512 MHz: the average, then the slowest of 10 pictures. **These numbers are calculated, not measured.**

| Scene | Release 1 | Release 2 |
|---|---|---|
| FLIGHT | 84 / 86 % | **76 / 79 %** |
| RACE | 74 / 75 % | **65 / 67 %** |
| CROWD | 92 / 93 % | **83 / 85 %** |
| BATTLE | 74 / 105 % | **61 / 73 %** |

- The two other cores need 3 to 4 % each.
- The file in the download ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,160 pictures and the sound were exactly the same as from release 1.
- No PC-FX game that was sold has been tried with this version.

## Install, build and license

Install it like [release 1](../README.md#install-in-retroarch). It has the same file name and takes its place. Keep the old file, so that you can go back. The console's own `pcfx.rom` is needed here too.

`./build.sh` in this folder builds it, result in `out/pcfx-release-2/`.

GPL-2.0-or-later ([text](../LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](../THIRD-PARTY-LICENSES.txt).
