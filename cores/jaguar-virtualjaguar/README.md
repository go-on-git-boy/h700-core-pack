# Atari Jaguar: Virtual Jaguar for the H700

[Virtual Jaguar](https://github.com/libretro/virtualjaguar-libretro) by Joseph Mattiello, David Raingeard, Shamus and contributors, at commit
`972d654ee509c249c094a485f9297b2a05c94bd7`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The original source and every finished core of it contain system programs that belong to Atari. So we publish only our changes. If you build the core, the result contains those programs and may not be passed on.

**Tested on: RG35XX SP**

## Results

[Jaguar Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/jaguar), version 2, on the handheld: **about 91 % speed. That isn't full speed.** The check number was right (`8E2DBFA8`).

| Scene | Speed | Pictures a second (lowest) in the console's own time |
|---|---|---|
| FLIGHT | about 80 % | 29.0 (23) |
| RACE | 99 % | 29.9 (30) |
| CROWD | 99 % | 29.9 (30) |
| BATTLE | 84 to 86 % | 29.3 (27) |

It took 68 to 99 % of one processor core. The original core wasn't measured on the handheld. **By an older calculation, which came out too low,** for version 1 of the benchmark, it needs 164 to 475 % of a processor core, and this one 58 to 72 %. The measured load was clearly higher than that.

A newer version, [release 2](release-2/README.md), needs less work in the two slow scenes by calculation. It has only been tested on a computer so far.

A clean build of what is here ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `8E2DBFA8`.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Graphics and sound processors:** their programs are translated into code for the handheld's processor.
- **Blitter:** the common ways of copying and shading are done in whole rows.
- **Picture:** objects are drawn faster.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No other file is needed.

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/virtualjaguar_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: GPL-3.0 ([text](LICENSE)).

This isn't a release by the makers of Virtual Jaguar. Please don't report problems with it to them.
