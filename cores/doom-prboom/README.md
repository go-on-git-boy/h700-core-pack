# Doom: PrBoom, PurCore build (PPRBOOM)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PrBoom](https://github.com/libretro/libretro-prboom) by id Software, TeamTNT, Florian Schulze, Colin Phipps, the PrBoom authors and the libretro team, at commit
`c444e6ece5c3855d31f1f9b86a2ce37908bb0ecd`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-doom-prboom-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 94 % speed in version 2 of our benchmark, the usual core 65 %. Uses up to four processor cores. Saved states repaired.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 31 | **58** | **65** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 8 | 13 | 13 |
| Speed, up to 25 | 0 | 17 | 20 |
| Stutter, up to 15 | 0 | 0 | 1 |
| Battery, up to 15 | 0 | 5 | 8 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Speed: 94 % on the handheld. The main part waits for its helpers in FLIGHT. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [Doom Engine Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/doom), version 2, at 320 x 200.

### This version, on an RG35XX SP

| | Usual PrBoom core | Version before | This version |
|---|---|---|---|
| Time for the four scenes (45.3 seconds is full speed) | 70.2 seconds | 48.1 seconds | **48.1 seconds**, twice |
| Speed | 65 % | 94 % | **94 %** |
| Highest load of one processor core | not measured | up to 99 % | **89 %** |

- **It isn't faster than the version before.** Only the busiest processor core has more room now, 56 % on average. Why it still isn't full speed isn't known yet.
- Continuing after the game had been closed completely worked.
- These runs were made with our own system. Other firmwares are untested, see the [main page](../../README.md).

### This version, on a computer

Up to three more processor cores now help with the walls, floors and ceilings, and with finding out which parts of the figures are hidden. By calculation, load of the busiest processor core, as a share of one core at 1512 MHz. **These numbers are calculated, not measured.** They come from short parts of each scene, so they can be off by a few per cent.

| Scene | Original | Version before | This version |
|---|---|---|---|
| FLIGHT | 207 % | 107 % | **85 %** |
| RACE | 106 % | 71 % | **53 %** (another part of the scene) |
| CROWD | 103 % | 46 % | not calculated |
| BATTLE | 36 % | 36 % | not calculated |

- The slowest pictures of FLIGHT still need 101 % (126 % before), and above 100 % the handheld can't keep up. The helpers need 7 to 18 % each.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,600 pictures and the sound were exactly the same as from the version before, with the right numbers: HITS 18, CRYSTALS 38, PLACES 50, GAME TIME 45.
- The title pages of the free games Freedoom 1 and 2, with their recorded runs, also gave the same pictures and sound.
- Saved states can be loaded in a fresh start, also those of the version before. In the middle of the run, a wall far away can be black for a moment, and later the pictures are the same again.
- **Not tried:** the games Doom, Heretic and Hexen themselves, and maps with floors above each other or portals.

<details>
<summary><b>Version before, on an RG35XX SP</b></summary>

| | Usual PrBoom core | Version before |
|---|---|---|
| Time for the four scenes (45.3 seconds is full speed) | 70.2 seconds | **48.1 seconds** |
| Speed | 65 % | **94 %** |

- The core took up to 99 % of one processor core, so it wasn't full speed yet.
- The numbers on the result page were right.
- Saving and loading a state worked, also after the game had been closed completely.
- These runs were made with our own system. Other firmwares are untested, see the [main page](../../README.md).

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

</details>

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Several processor cores:** walls, floors and the hiding of figures are shared between up to four. **The core option "Threaded Rendering" has to be "Auto", which is the new default.** If your player has stored it as "Off", change it once.
- **Repair, sky boxes and portals:** with several threads, the original left out the sky inside them. We had no game with a sky box to try it.
- **Floors and ceilings:** only the columns in use are cleared and compared, and they are cut into fewer pieces.
- **Figures:** compared only with the walls in their part of the screen.
- **Walls:** smaller records and a tighter loop. What the drawing reads of a room or wall lies together in memory.
- **Repaired, saved states:** their size no longer depends on the level, so a player that asks at the start accepts them later. A state can be loaded before the first picture, and one from the result page of Doom works after a fresh start. **Saved states of other PrBoom versions may be refused.** Saves inside a game are not affected.
- **Order of the program:** [profile.txt](profile.txt) tells the compiler which lines run most. It changes no result.
- **Left out:** the drawing with the graphics chip. This core draws with the processor.

## Install in RetroArch

1. Unpack the download.
2. Copy `prboom_h700_libretro.so` to the folder of RetroArch's cores and `prboom_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Doom (PrBoom for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The file `prboom.wad` is needed in the system folder. It belongs to PrBoom and is free (GPL): [get it here](https://github.com/libretro/libretro-prboom/raw/c444e6ece5c3855d31f1f9b86a2ce37908bb0ecd/prboom.wad). Doom's own game files aren't included. The benchmark and [Freedoom](https://freedoom.github.io) need no file of Doom.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/prboom_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PrBoom. Please don't report problems with it to them.
