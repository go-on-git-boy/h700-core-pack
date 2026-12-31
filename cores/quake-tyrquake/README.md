# Quake: TyrQuake, PurCore build (PQUAKE)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[TyrQuake](https://github.com/libretro/tyrquake) by id Software, Kevin Shanahan (Tyrann) and contributors, at commit
`cb8e54fc05570d707b7fb9d1cf7bc249e3051cbe`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-quake-tyrquake-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** About 98 % speed. In the heaviest scene one processor core is still full. Uses two processor cores. No saved states. Starts in NextUI's own player, where the original stops at its start text.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 40 | **67** | **62** |
| Runs, up to 10 | 0 | 10 | 10 |
| Faults, up to 15 | 10 | 10 | 10 |
| Speed, up to 25 | 16 | 25 | 24 |
| Stutter, up to 15 | 0 | 7 | 3 |
| Battery, up to 15 | 4 | 5 | 5 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Saved states. No room in FLIGHT. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [Quake Engine Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/quake), version 1, at 320 x 200.

### This version, on an RG35XX SP

It ran the whole benchmark at **about 98 % speed:** 42.6 and 42.8 seconds instead of 42.0. The version before needed 43.0. The check number was right.

- The busiest part took 68 % of one processor core on average. **In FLIGHT it still reached 98 to 99 %,** much more than calculated, so there is no room left there. The second core was busy to 29 %.
- "Restart" works. **Saving and loading a state doesn't:** nothing happens, and continuing later starts from the beginning.
- The times were taken from pictures of the screen, to about half a second. The sound output was running, but nobody has listened to it yet.
- These runs were made with our own system. Other firmwares are untested, see the [main page](../../README.md).

### This version, on a computer

A second processor core now fills the picture while the first one goes on with the game. By calculation, load as a share of one processor core at 1512 MHz. **These numbers are calculated, not measured.**

| Scene | Original | Version before | This version, busiest core | This version, second core |
|---|---|---|---|---|
| FLIGHT | 122 % | 106 % | **78 %** | 42 to 46 % |
| RACE | 89 % | 78 % | **50 to 52 %** | 33 % |

- For the version before, CROWD was 87 % and BATTLE 32 %. They weren't calculated again.
- As ARM code in a simulated processor (qemu), all 3,500 pictures and the sound were exactly the same as from the version before, in two runs with the file in the download.
- Pictures were also the same with other settings: 640 x 480, smooth shading, translucent water, coloured light and shadows, and under water.
- The game Quake itself wasn't tried.

<details>
<summary><b>Version before, on an RG35XX SP</b></summary>

It ran the whole benchmark at **about 98 % speed:** 43.0 seconds instead of 42.0. The check number was right. The busiest part took up to 99 % of one processor core, in FLIGHT. The time was taken from pictures of the screen, to about half a second.

- The original core wasn't measured there.
- The sound output was running, but nobody has listened to it yet.
- "Restart" in the pause menu works with the benchmark file of December 24, 2026, evening, or newer. The first file had a fault there.
- This run was made with our own system. Other firmwares are untested, see the [main page](../../README.md).

</details>

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `40E6B0A5`.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Two processor cores:** walls, water, sky and figures are filled by a thread of its own, in the same order as before. The picture is the same and comes no later.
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

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/tyrquake_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of TyrQuake. Please don't report problems with it to them.
