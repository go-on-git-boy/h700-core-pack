# Doom: PrBoom for the H700

[PrBoom](https://github.com/libretro/libretro-prboom) by id Software, TeamTNT, Florian Schulze, Colin Phipps, the PrBoom authors and the libretro team, at commit
`c444e6ece5c3855d31f1f9b86a2ce37908bb0ecd`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-doom-prboom-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

Everything here is for the [Doom Engine Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/engines/doom), version 2, at 320 x 200.

### On an RG35XX SP

| | Usual PrBoom core | This core |
|---|---|---|
| Time for the four scenes (45.3 seconds is full speed) | 70.2 seconds | **48.1 seconds** |
| Speed | 65 % | **94 %** |

- **So it isn't full speed yet.** The core took up to 99 % of one processor core.
- The numbers on the result page were right.
- Saving and loading a state worked, also after the game had been closed completely.

### On a computer

By calculation, load of one processor core at 1512 MHz. **These numbers are calculated, not measured.** They come from short parts of each scene, so they can be off by a few per cent.

| Scene | Original | This core |
|---|---|---|
| FLIGHT | 207 % | **108 %** |
| RACE | 106 % | **71 %** |
| CROWD | 103 % | **46 %** |
| BATTLE | 36 % | **36 %** |

- Above 100 % the handheld can't keep up. **So FLIGHT stays slightly too heavy.**
- The benchmark and the title pages of the free games Freedoom 1 and 2, with their recorded runs, gave the same 21,580 pictures and the same sound as the original.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right numbers: HITS 18, CRYSTALS 38, PLACES 50, GAME TIME 45.
- A state saved in the middle of the run or on the result page could be loaded in a fresh start. In the middle of the run, a wall far away was black for a moment, and later the pictures were the same again.
- **Not tried:** the games Doom, Heretic and Hexen themselves, maps with floors above each other or portals, true colour, larger pictures and the option for several threads.

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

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

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/prboom_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PrBoom. Please don't report problems with it to them.
