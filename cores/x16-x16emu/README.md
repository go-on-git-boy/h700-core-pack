# Commander X16: x16emu, PurCore build (PX16)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[x16emu](https://github.com/WizzardSK/x16emu-libretro) by Michael Steil, Frank van den Hoef and the X16 community, at commit
`9b492982f078cf3a16583380b485616e953d3ca6`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-x16-x16emu-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 98 % speed.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 36 | **78** | **76** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 13 | 15 | 15 |
| Speed, up to 25 | 0 | 25 | 24 |
| Stutter, up to 15 | 0 | 6 | 6 |
| Battery, up to 15 | 0 | 9 | 8 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Processor use. No other program tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [X16 Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/x16), version 1.

### This version, on an RG35XX SP

**98 % speed:** 42.9 seconds instead of 42.0, with at most 79 % of one processor core, and the right check number (`6B1C1CB6`). The version before took up to 99 %. The time was taken from pictures of the screen, to about half a second. The sound output was running, but nobody has listened to it yet.

### This version, on a computer

By calculation, load of one processor core at 1512 MHz: the average, then the slowest of 10 pictures. **These numbers are calculated, not measured.**

| Scene | Version before | This version |
|---|---|---|
| FLIGHT | 88 / 111 % | **65 / 83 %** |
| RACE | 71 / 73 % | **59 / 61 %** |
| CROWD | 56 / 58 % | **52 / 54 %** |
| BATTLE | 61 / 73 % | **53 / 60 %** |

- All 3,360 pictures and the sound were exactly the same as from the version before.
- 900 random test programs for the drawing also gave the same pictures and sound, apart from the repair of the sprites below.
- No other X16 program has been tried with this version.

<details>
<summary><b>Version before, on an RG35XX SP</b></summary>

It took 42.3 seconds instead of 42, with at most 99 % of one processor core, and showed the right check number (`6B1C1CB6`). A still earlier one ran at **97 to 100 % speed**, with 49 to 99 % of one processor core:

| Scene | Pictures a second (lowest) in the computer's own time |
|---|---|
| FLIGHT | 20.0 (20) |
| RACE | 30.0 (30) |
| CROWD | 30.0 (30) |
| BATTLE | 14.7 (14) |

- The original core wasn't measured on the handheld. **By an older calculation, which came out too low,** it needs 143 to 266 % of a processor core, and our first version 27 to 65 %.

</details>

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `6B1C1CB6`.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Processor:** a faster way through the computer's instructions.
- **Picture:** whole lines are drawn at once. A program can prepare its next picture in the video memory without the current line being drawn again. At double size only the 320 points that are shown are worked out, not 640. The figures (sprites) of a line are drawn once, as long as nothing about them changes.
- **Sound:** faster mixing.
- **Repair:** a sprite that runs over the end of the video memory continues at its beginning. The original shows random points there.

## Install in RetroArch

1. Unpack the download.
2. Copy `x16emu_h700_libretro.so` to the folder of RetroArch's cores and `x16emu_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Commander X16 (x16emu for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The computer's own `rom.bin` is needed in the folder `x16` of the system folder. It isn't included. You get it with the [official emulator](https://github.com/X16Community/x16-emulator/releases).

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/x16emu_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: BSD-2-Clause ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of x16emu. Please don't report problems with it to them.
