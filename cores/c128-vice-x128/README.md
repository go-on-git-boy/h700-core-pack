# Commodore 128: VICE x128, PurCore build (PC128)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[VICE x128](https://github.com/libretro/vice-libretro) by the VICE team and the libretro team, at commit
`cd72607de795d70fee50b77b8ada053c7847ef55`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The original source and every finished core of it contain system programs that belong to Commodore's successors. So we publish only our changes. If you build the core, the result contains those programs and may not be passed on.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 53 % of one processor core. "Restart" repaired.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 66 | **80** | **79** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 8 | 13 | 13 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 6 | 11 | 11 |
| Battery, up to 15 | 7 | 11 | 10 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Disks, tapes, cartridges and CP/M not tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**On an RG35XX SP:** full speed in version 1 of the benchmark, 41.8 seconds instead of 42, with at most 53 % of one processor core, and the right check number (`EF53E96C`). "Restart" in the middle of the run worked. Version 2 ran at full speed too: 42.4 seconds, with at most 53 % and the right check number (`07DABD46`). The time was taken from pictures of the screen, to about half a second. The sound output was running, but nobody has listened to it yet.

By calculation, not measured: load in the C128 game of our [C64 and C128 Benchmarks](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/c64-c128), version 1, as a share of one processor core at 1512 MHz. The second number is the slowest of 20 pictures of the scene.

| Scene | Original | This core |
|---|---|---|
| FLIGHT | 81 / 86 % | **44 / 48 %** |
| RACE | 82 / 88 % | **45 / 49 %** |
| CROWD | 81 / 87 % | **44 / 49 %** |
| BATTLE | 80 / 83 % | **43 / 46 %** |

With version 2 of the benchmark this core needs about the same: 45 % in every scene, and 55 % for the slowest picture. That is calculated too. Version 2 also ran whole in it on a computer, also after a restart in the middle, with the right check number `07DABD46`.

The original core reaches full speed in this game on the handheld, with up to 92 % of one processor core. This one leaves more room.

- All 2,800 pictures and the whole sound of version 1 were the same as from the original core. For this test both got a fixed clock, and the noise fault below was repaired in both.
- After a restart in the middle of a run, this core reached the result page with the right check number, and the original stopped at garbled letters.
- **Not tried:** disk and tape games, cartridges, CP/M and two sound chips. Nobody has listened to the sound. When you switch to the 80 column picture, the first picture may show old lines.

A clean build of what is here ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `EF53E96C`.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Sound chip:** it works on up to 256 clock steps at once instead of one by one, and the sound is calculated for 16 picture lines together.
- **Picture:** the second picture with 80 columns isn't drawn while the one with 40 columns is shown. Its timing goes on.
- **Processor:** it runs a whole picture without leaving its loop.
- **Repair:** "Restart" could leave garbled letters instead of the game. The program was put into memory while the computer was still looking for a disk to start from.
- **Repair:** a counter for the noise of the newer sound chip (8580) had no set value at the start.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No other file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/vice_x128_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)).

This isn't a release by the makers of VICE x128. Please don't report problems with it to them.
