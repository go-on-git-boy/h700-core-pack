# Game Boy Advance: mGBA, PurCore build (PGBA)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[mGBA](https://github.com/libretro/mgba) by Jeffrey Pfau (endrift), contributors and the libretro team, at commit
`0756cfb071bf1031b60777cfa02efa360a015c32`, plus [h700.patch](h700.patch), then [h700-extras.patch](h700-extras.patch) and [h700-pictures-under.patch](h700-pictures-under.patch).

**[Download](../../downloads/h700-gba-mgba-4.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP** (release 1). **Release 4, the download here, has not run on the handheld yet.** The handheld numbers and the score below are release 1's.

<!-- score -->
**In short:** Full speed with at most 55 % of one processor core, the usual core 59 %. So this one only leaves a little more room. It is the more exact of the two emulators, gpSP is the lighter one.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 81 | **84** | **83°** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 15 | 15 | 15 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 9 | 11 | 10 |
| Battery, up to 15 | 9 | 10 | 10 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. °: measured with the version before.

Still to gain: Processor use. Saved states not tried on the handheld, and no bought game. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

### Extra features for your own games

This core gives Game Boy Advance games things a real GBA doesn't have: a faster processor, sharp full-colour pictures, a link between two handhelds, the date and time, and more. A game asks whether they are there; other games run as before.

**[The guide, with header, example and tools](extras/README.md)**, which also says what has run on a handheld and what on a computer only. To give an existing game a faster processor: `extras/tools/h700_patch.py`.

New in release 4: a fault is fixed that hid a full-colour picture where another layer lay under it. On a computer it gave the same pictures and sound as release 3 in nine test programs (2026-12-30).

New in release 3: a 640x480 picture for games with a picture file when the screen scaling is Fullscreen, and pictures that lie over sprites. Both are checked on a computer only.

Release 3 gave the same pictures, sound and saved states as release 1 on a computer, in our three Game Boy benchmarks and three test programs (2026-12-29). The estimated load on the GBA Benchmark is the same.

### Speed and checks

**Two cores for the Game Boy Advance are in this pack for a reason:** they are different emulators. [gpSP](../gba-gpsp/README.md) is much lighter, mGBA is the more exact one. mGBA also runs games of the Game Boy and Game Boy Color.

Everything here is for the [GBA Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/gba), version 2.

### On an RG35XX SP

| | Usual mGBA core | This core |
|---|---|---|
| Time for the whole run (42.2 seconds is full speed) | 42.2 seconds | 42.8 seconds |
| Load of one processor core, average | 47 % | **46 %** |
| The same, highest | 59 % | **55 %** |

- **The gain is small, much smaller than calculated.** Both cores run at full speed. This is one run of each, and the times are taken from pictures, to about half a second.
- The check number was right in both runs (`59E58809`).
- Saved states weren't tried there, and nobody has listened to the sound yet.

**Version 4 of the benchmark, the newest one** (2026-12-27): full speed with this core, 60 pictures a second in every scene, right check number `1708454A`. Busiest thread: **48 % of a processor core**, against about 60 % for the official mGBA build (0756cfb).

### On a computer

By calculation, load as a share of one processor core at 1512 MHz. **These numbers are calculated, not measured.**

| Place in the run | Usual core, typical | This core, typical | Usual core, slowest pictures | This core, slowest pictures |
|---|---|---|---|---|
| Picture 700, FLIGHT | 39 % | **32 %** | 40 % | **33 %** |
| Picture 1,300, RACE | 30 % | **24 %** | 31 % | **25 %** |
| Picture 1,900, CROWD | 45 % | **36 %** | 46 % | **37 %** |
| Picture 2,500, BATTLE | 54 % | **40 %** | 58 % | **43 %** |

Some free games: Good Boy Advance 30 to 21 %, Holy Hell 35 to 28 %, Push It 31 to 25 %, Castle Master 25 to 22 %, Anguna 15 to 14 %.

- **This core won't look faster.** The usual core is fast enough for full speed too. The gain is room for a lower clock, for the battery, and for a faster fast-forward.
- A clean build of what is here (release 1) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,400 pictures and the sound were exactly the same as from the original core, with the right check number `59E58809`.
- Version 3 of the benchmark, which is heavier and newer than these numbers, showed its right check number `D1B6EF64` in this core too, on a computer.
- 71 free Game Boy Advance games (1,461 pictures each), 9 free games for the Game Boy and Game Boy Color, and a test game that does random things also gave the same pictures and sound.
- Saved states work in a fresh start, also those of the original core, and go on exactly as they do there.
- **Not tried:** bought games, saves inside a game and the link cable. The program for saves is unchanged.

The download is release 4. It hasn't run on the handheld. Release 1's file ran there in the night of 2026-12-27 to 28.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Extra features for games** (releases 2 to 4): see the [guide](extras/README.md).
- **Drawing:** backgrounds, sprites, blending and fading work on 8 points at once.
- **Processor:** every instruction goes straight on to the next one instead of back to a loop. The two work memories and the cartridge are read in a shorter way.
- **Copying (DMA):** plain memory is copied in one go up to the next event.
- **Order of the program:** [profile.txt](profile.txt) tells the compiler which lines run most. It changes no result.

## Install in RetroArch

1. Unpack the download.
2. Copy `mgba_h700_libretro.so` to the folder of RetroArch's cores and `mgba_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Game Boy Advance (mGBA for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed. If `gba_bios.bin` lies in the system folder, the core can use it. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/mgba_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: MPL-2.0 ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of mGBA. Please don't report problems with it to them.
