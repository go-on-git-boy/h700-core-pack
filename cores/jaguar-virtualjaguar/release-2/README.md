# Atari Jaguar: Virtual Jaguar for the H700, release 2

The next version of our [Jaguar core](../README.md), from the same original:
[Virtual Jaguar](https://github.com/libretro/virtualjaguar-libretro) by Joseph Mattiello, David Raingeard, Shamus and contributors, at commit
`972d654ee509c249c094a485f9297b2a05c94bd7`, plus [h700.patch](h700.patch). The patch holds all changes, also those of release 1.

**There is no finished core to download.** The original source and every finished core of it contain system programs that belong to Atari. So we publish only our changes. If you build the core, the result contains those programs and may not be passed on.

**Tested on: PC. It hasn't run on the handheld yet.** Until it has, [release 1](../README.md) is the one we recommend.

## Results

Load of the emulator in [Jaguar Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/jaguar), version 2, as a share of one processor core at 1512 MHz.
**This is calculated, not measured.** Above 100 % the handheld can't keep up.

| Scene | Release 1 | Release 2 | Speed of release 1, measured on the RG35XX SP |
|---|---|---|---|
| FLIGHT | 107 % | **77 %** | about 80 % |
| RACE | 68 % | **61 %** | 99 % |
| CROWD | 68 % | **61 %** | 99 % |
| BATTLE | 102 % | **80 %** | 84 to 86 % |

These numbers come from a better model of the processor than the ones on the page of release 1, so the two can't be compared.
Whether release 2 reaches full speed can only be told by a run on the handheld.

A clean build of what is here ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number (`8E2DBFA8`).
In such runs its pictures, sound and saved states were the same as those of release 1.

## What is new

- **Graphics and sound processors:** their translated programs lie close together in memory, about 90 KB for a picture instead of about 600 KB. The processor finds much more of them in its fast memory.
- **Main processor:** loops in which it only waits are skipped, also when it waits for the graphics processor.
- **Blitter:** a copy starts without leaving the fast part of the emulator.
- **Order of the program:** [profile.txt](profile.txt) tells the compiler which lines run most. It changes no result.

## Build, install and license

`./build.sh` in this folder builds it, result in `out/jaguar-release-2/`. It needs `profile.txt` from this folder.

Install it like [release 1](../README.md#install-in-retroarch). It has the same file name and takes its place. Keep the old file, so that you can go back.

GPL-3.0 ([text](../LICENSE)).
