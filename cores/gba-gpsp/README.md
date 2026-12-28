# Game Boy Advance: gpSP for the H700

[All cores](../../README.md) · [Results](../../RESULTS.md)

[gpSP](https://github.com/libretro/gpsp) by Exophase, notaz, David Guillen Fandos and contributors, at commit
`b14830e37b4445ad28a07b40d317a6af9785a75f`, unchanged.

**[Download](../../downloads/h700-gba-gpsp-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** gpSP's own translator to ARM code switched on, the source is unchanged. Needs 5 to 12 % of a processor core in our benchmark, by calculation, libretro's own arm64 build without the translator 29 to 35 %. Both are fast enough, so this one only leaves more room. **A gpSP that comes with a firmware can already have the translator**, as on our RG35XX SP. Then this one brings nothing new.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 77 | **85** | **–** |
| Runs, up to 10 | 10 | 10 | – |
| Faults, up to 15 | 11 | 11 | – |
| Speed, up to 25 | 25 | 25 | – |
| Stutter, up to 15 | 6 | 15 | – |
| Battery, up to 15 | 12 | 14 | – |
| Accuracy, up to 20 | 13 | 10 | – |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. It has no number there yet.

Still to gain: Four free games crash. Timing a little off, so not every picture is the same. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**The source is unchanged.** gpSP has a translator that turns the program of a game into the processor's own instructions. The arm64 build that we got from libretro (v1.1.0, 6d362f6) is made without it and works through every instruction one by one. This build has the translator switched on.

**The gain is only against that build of libretro.** The gpSP that comes with a handheld's firmware can already have the translator. The one on our RG35XX SP has it, so this core brings nothing new there. If the core options show "Dynamic Recompiler", yours has it too.

By calculation, load in the [GBA Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/gba), version 2, as a share of one processor core at 1512 MHz. **These numbers are calculated, not measured.**

| Scene | libretro's build, typical | This core, typical | libretro's build, slowest pictures | This core, slowest pictures |
|---|---|---|---|---|
| FLIGHT | 35 % | **12 %** | 36 % | **12 %** |
| RACE | 29 % | **6 %** | 30 % | **6 %** |
| CROWD | 35 % | **12 %** | 36 % | **12 %** |
| BATTLE | 30 % | **5 %** | 85 % | **8 %** |

- **This core won't look faster in the benchmark.** By calculation libretro's build is fast enough too. The gain is room for a lower clock and for the battery.
- **It ran on an RG35XX SP at full speed** (2026-12-28).
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `59E58809`.
- Version 3 of the benchmark, which is heavier and newer than these numbers, showed its right check number `D1B6EF64` in this core too, on a computer. Version 4 in the new look, the newest, ran at full speed on the handheld with this core on 2026-12-28, with the right check number.
- **Not every picture is the same as in the usual core.** The translator counts the console's time a little differently. In the benchmark 3,023 of 3,061 pictures were the same, and the sound came 0.2 milliseconds later.
- We tried 77 free games in both cores, 1,400 pictures each. 72 ran in both. Battle Picross crashed only the usual core, Factory Bots only this one. Moshpit, Shapes and Snake in the Grass crashed both.
- Saved states of the benchmark work in a fresh start, also those of the usual core. Saves inside a game weren't tested.
- **No bought game was tried.** If a game misbehaves, set the core option "Dynamic Recompiler" to "disabled" for it. Then the core works like the usual one.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Nothing in the source.** The build script switches gpSP's own translator to ARM code on (`platform=arm64`). The core option "Dynamic Recompiler" appears with it.

## Install in RetroArch

1. Unpack the download.
2. Copy `gpsp_h700_libretro.so` to the folder of RetroArch's cores and `gpsp_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Game Boy Advance (gpSP for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed. The core has a free replacement in it, which isn't Nintendo's. If `gba_bios.bin` lies in the system folder, the core can use that. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/gpsp_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0 ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of gpSP. Please don't report problems with it to them.
