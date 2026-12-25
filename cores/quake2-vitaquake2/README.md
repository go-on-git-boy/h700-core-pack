# Quake II: vitaQuakeII for the H700

[vitaQuakeII](https://github.com/libretro/vitaquake2) by id Software, Rinnegatamante, the libretro team and contributors, at commit
`dcacaf52c22f5bc669dad457f038152fdf277953`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-quake2-vitaquake2-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC**

## Results

**It hasn't run on the handheld yet.** Its load was calculated, not measured, for the [Quake II Engine Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/engines/quake2) at 320 x 240, as a share of one processor core at 1512 MHz:

| Scene | Original, average | This core, busiest processor core, average | Original, slowest pictures | This core, slowest pictures |
|---|---|---|---|---|
| FLIGHT | 201 % | **97 %** | 211 % | **104 %** |
| RACE | 93 % | **82 %** | 98 % | **82 %** |
| CROWD | not calculated | **under 39 %** | not calculated | **under 47 %** |
| BATTLE | not calculated | not calculated | not calculated | not calculated |

- Above 100 % the handheld can't keep up. **So the slowest pictures of FLIGHT stay slightly too heavy.**
- In FLIGHT it also uses two more processor cores, at 14 % each.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,300 pictures and the sound of the benchmark were exactly the same as from the original core at 320 x 240. The game Quake II itself and its mission packs weren't tried.

## What was changed

- **Lit walls:** drawn eight points at a time, on up to three processor cores, and only where a light changed them.
- **Figures, sky, copy to the screen:** the inner steps are faster.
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
