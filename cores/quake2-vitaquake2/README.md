# Quake II: vitaQuakeII, PurCore build (PQUAKE2)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[vitaQuakeII](https://github.com/libretro/vitaquake2) by id Software, Rinnegatamante, the libretro team and contributors, at commit
`dcacaf52c22f5bc669dad457f038152fdf277953`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-quake2-vitaquake2-3.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** About 97 % speed, not quite full speed yet. By calculation the original is far too heavy for the handheld. Uses three processor cores. No saved states, "Restart" does nothing. Starts in NextUI's own player, where the original crashes or stays black. Without the mission pack Zaero.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 11 | **61** | **56** |
| Runs, up to 10 | 0 | 10 | 10 |
| Faults, up to 15 | 3 | 5 | 5 |
| Speed, up to 25 | 0 | 25 | 23 |
| Stutter, up to 15 | 0 | 8 | 5 |
| Battery, up to 15 | 0 | 5 | 5 |
| Accuracy, up to 20 | 8 | 8 | 8 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Saved states, Restart, speed (95 %). [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [Quake II Engine Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/quake2). It shows no check number.

### This version, on an RG35XX SP

It ran at **about 97 % speed. That isn't quite full speed yet.** It took 44.0 seconds. Full speed for this benchmark is 42.8 seconds, counted in an emulator on a computer (this page said 42.0 before). The version before took 45.7.

- The busiest part took 53 % of one processor core on average, and at most 83 %. Two helpers took 23 % each.
- **"Restart" in the pause menu does nothing, and there are no saved states.** The original core has neither.
- The time was taken from pictures of the screen, to about half a second. The sound output was running, but nobody has listened to it yet.
- These runs were made with our own system. Other firmwares are untested, see the [main page](../../README.md).

### This version, on a computer

It is made for the scene FLIGHT, which was still too heavy on the handheld. The main processor core was nearly full there, while the two helpers had little to do. By calculation, load of the busiest processor core at 320 x 240, as a share of one core at 1512 MHz. **These numbers are calculated, not measured.**

| Part of the run, from picture | Version before | This version |
|---|---|---|
| 350, FLIGHT | 91 % | **64 %** |
| 450, FLIGHT | 96 % | **68 %** |
| 1,300, a later scene | 54 % | **38 %** |

- Each number comes from 8 or 12 pictures. The slowest single picture needs 75 % instead of 102 %.
- Two other cores need 17 to 31 % each.
- The file in the download ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,820 pictures and the sound were exactly the same as from the version before.
- Pictures were also the same with other settings: 640 x 480 and 800 x 600, coloured light off, true colour sky off, dithering on, and the weapon in the left hand.
- The game Quake II itself and its mission packs weren't tried.

<details>
<summary><b>Version before, on an RG35XX SP</b></summary>

It ran at **about 92 % speed. That isn't full speed.** It took 45.7 seconds instead of 42.0, and the first version was just as fast.

| Scene | Time, 10.5 seconds are full speed |
|---|---|
| FLIGHT | 12.8 seconds, about 82 % speed |
| RACE | 11.5 seconds |
| CROWD and BATTLE together | 21.4 seconds |

- In FLIGHT the busiest part took 93 % of a processor core, and two others about 14 % each.
- The times were taken from pictures of the screen, to about half a second.
- The sound output was running, but nobody has listened to it yet.
- The original core wasn't measured there. By calculation it needs 201 % of a processor core in FLIGHT and 93 % in RACE.
- This run was made with our own system. Other firmwares are untested, see the [main page](../../README.md).

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

</details>

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Lit walls:** drawn eight points at a time, on up to three processor cores, and only where a light changed them.
- **Walls, water, sky and figures:** drawn on three processor cores together, each has its own part of the picture. The points of the figures are worked out on the two helpers, while the main core draws the world.
- **Lights:** the helpers also mark what each light reaches.
- **Order of the program:** [profile.txt](profile.txt) tells the compiler which lines run most. It changes no result.
- **Sky, copy to the screen:** the inner steps are faster.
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

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/vitaquake2_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of vitaQuakeII. Please don't report problems with it to them.
