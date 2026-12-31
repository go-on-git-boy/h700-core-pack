# Atari Jaguar: Virtual Jaguar, PurCore build (PJAGUAR)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Virtual Jaguar](https://github.com/libretro/virtualjaguar-libretro) by Joseph Mattiello, David Raingeard, Shamus and contributors, at commit
`972d654ee509c249c094a485f9297b2a05c94bd7`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The original source and every finished core of it contain system programs that belong to Atari. So we publish only our changes. If you build the core, the result contains those programs and may not be passed on.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 99 % speed.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 36 | **73** | **74** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 13 | 15 | 15 |
| Speed, up to 25 | 0 | 25 | 25 |
| Stutter, up to 15 | 0 | 2 | 5 |
| Battery, up to 15 | 0 | 8 | 6 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Processor use and the slowest pictures in FLIGHT and BATTLE. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

[Jaguar Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/jaguar), version 2, on the handheld: **99 % speed.** It took 42.4 seconds instead of 42.0. The check number was right (`8E2DBFA8`).

| Scene | Pictures a second (lowest) in the console's own time |
|---|---|
| FLIGHT | 29.0 (23) |
| RACE | 29.9 (30) |
| CROWD | 29.9 (30) |
| BATTLE | 29.3 (27) |

- The busiest part took up to 89 % of one processor core. The time was taken from pictures of the screen, to about half a second.
- The version before reached about 91 % speed on the handheld.
- The original core wasn't measured there. **By an older calculation, which came out too low,** for version 1 of the benchmark, it needs 164 to 475 % of a processor core.
- The sound output was running, but nobody has listened to it yet.

The file that ran on the handheld was our own earlier build of the same changes. A build from this page hasn't run on the handheld itself.

By calculation, load of the emulator in version 2 of the benchmark, as a share of one processor core at 1512 MHz.
**These numbers are calculated, not measured.** Above 100 % the handheld can't keep up.

| Scene | Version before | This version | Speed of the version before, measured on the RG35XX SP |
|---|---|---|---|
| FLIGHT | 107 % | **77 %** | about 80 % |
| RACE | 68 % | **61 %** | 99 % |
| CROWD | 68 % | **61 %** | 99 % |
| BATTLE | 102 % | **80 %** | 84 to 86 % |

A clean build of what is here ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `8E2DBFA8`.

A build made from what is here, byte for byte the same, ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Graphics and sound processors:** their programs are translated into code for the handheld's processor. The translated programs lie close together in memory, so the processor finds much more of them in its fast memory.
- **Main processor:** loops in which it only waits are skipped, also when it waits for the graphics processor.
- **Blitter:** the common ways of copying and shading are done in whole rows, and a copy starts without leaving the fast part of the emulator.
- **Picture:** objects are drawn faster.
- **Order of the program:** [profile.txt](profile.txt) tells the compiler which lines run most. It changes no result.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No other file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/virtualjaguar_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-3.0 ([text](LICENSE)).

This isn't a release by the makers of Virtual Jaguar. Please don't report problems with it to them.
