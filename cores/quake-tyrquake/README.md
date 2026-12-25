# Quake: TyrQuake for the H700

[TyrQuake](https://github.com/libretro/tyrquake) by id Software, Kevin Shanahan (Tyrann) and contributors, at commit
`cb8e54fc05570d707b7fb9d1cf7bc249e3051cbe`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-quake-tyrquake-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

On the handheld it ran the whole [Quake Engine Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/engines/quake) at **about 98 % speed:** 43.0 seconds instead of 42.0. The check number was right. The busiest part took up to 99 % of one processor core, in FLIGHT. The time was taken from pictures of the screen, to about half a second.

- The original core wasn't measured there.
- The sound output was running, but nobody has listened to it yet.
- "Restart" in the pause menu ended in Quake's text console with the first file of the benchmark. That was a fault of the file, not of the core. The file of December 24, 2026, evening, starts again as it should. We saw this on a computer.

How much work it saves, by calculation, at 320 x 200, as a share of one processor core at 1512 MHz:

| Scene | Original, average | This core, average | Original, slowest pictures | This core, slowest pictures |
|---|---|---|---|---|
| FLIGHT | 122 % | **103 %** | 129 % | **108 %** |
| RACE | 89 % | **77 %** | 93 % | **82 %** |
| CROWD | 119 % | **87 %** | 123 % | **89 %** |
| BATTLE | not calculated | **32 %** | not calculated | **37 %** |

- Above 100 % the handheld can't keep up. **So FLIGHT stays slightly too heavy,** which fits the run on the handheld.
- As ARM code in a simulated processor (qemu), all 3,360 pictures and the sound of the benchmark were exactly the same as from the original core. The game Quake itself wasn't tried.

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `40E6B0A5`.

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Figures, sky, walls:** the inner steps of drawing are faster.
- **Game program:** a faster way through the instructions of the game's own program (QuakeC).
- **Repair:** in NextUI's own player the original core stays at its start text forever. The player agrees to a request for the graphics system Vulkan, but never provides it. If a player can't name a graphics system, the setting "auto" now draws with the processor. We saw this work in NextUI's player on a computer. In RetroArch nothing changes.

## Install in RetroArch

1. Unpack the download.
2. Copy `tyrquake_h700_libretro.so` to the folder of RetroArch's cores and `tyrquake_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Quake (TyrQuake for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens files named `pak0.pak`. They have to keep their name and stay in a folder `id1`. For the load above, set the core option "Renderer" (`tyrquake_renderer`) to software and start the game again. Quake's own game files aren't included.

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/tyrquake_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of TyrQuake. Please don't report problems with it to them.
