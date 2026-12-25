# Commander X16: x16emu for the H700, release 2

The next version of our [Commander X16 core](../README.md), from the same original:
[x16emu](https://github.com/WizzardSK/x16emu-libretro) by Michael Steil, Frank van den Hoef and the X16 community, at commit
`9b492982f078cf3a16583380b485616e953d3ca6`, plus [h700.patch](h700.patch). The patch holds all changes, also those of release 1.

**[Download](../../../downloads/h700-x16-x16emu-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC only.** It has not run on a handheld yet. Until it has, [release 1](../README.md) is the tested one.

## What is new

All of it is in the drawing.

- **Fewer lines drawn twice:** a program can prepare its next picture in the video memory without the current line being drawn again.
- **Less to draw:** at double size only the 320 points that are shown are worked out, not 640. The figures (sprites) of a line are drawn once, as long as nothing about them changes.
- **Repair:** a sprite that runs over the end of the video memory continues at its beginning. The original shows random points there.

## Results

By calculation, load of one processor core at 1512 MHz in the [X16 Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/computers/x16), version 1: the average, then the slowest of 10 pictures. **These numbers are calculated, not measured.**

| Scene | Release 1 | Release 2 |
|---|---|---|
| FLIGHT | 88 / 111 % | **65 / 83 %** |
| RACE | 71 / 73 % | **59 / 61 %** |
| CROWD | 56 / 58 % | **52 / 54 %** |
| BATTLE | 61 / 73 % | **53 / 60 %** |

- The file in the download ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,360 pictures and the sound were exactly the same as from release 1, and the check number was right (`6B1C1CB6`).
- 900 random test programs for the drawing also gave the same pictures and sound, apart from the repair.
- No other X16 program has been tried with this version.

## Install, build and license

Install it like [release 1](../README.md#install-in-retroarch). It has the same file name and takes its place. Keep the old file, so that you can go back. The computer's own `rom.bin` is needed here too.

`./build.sh` in this folder builds it, result in `out/x16-release-2/`.

BSD-2-Clause ([text](../LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](../THIRD-PARTY-LICENSES.txt).
