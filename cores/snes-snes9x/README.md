# Super Nintendo: Snes9x, PurCore build (PSFC)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Snes9x](https://github.com/libretro/snes9x) by the Snes9x team (Gary Henderson, Jerremy Koot, BearOso, OV2 and many others, all named in the license) and the libretro team, at commit
`af870e0e46e02c64818d02db221040cc06d4aafc`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-snes-snes9x-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 64 % of one processor core, the usual core 70 %. So this one only leaves more room, and only for games with the Super FX chip. **No commercial use.**

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 79 | **83** | **82** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 15 | 15 | 15 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 8 | 10 | 9 |
| Battery, up to 15 | 8 | 10 | 10 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Processor use. No bought game tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [SNES Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/snes), version 2. It uses the Super FX chip, a second processor in the cartridges of games such as Star Fox or Yoshi's Island.

### On an RG35XX SP

| | Usual Snes9x core | This core |
|---|---|---|
| Time for the whole run (42 seconds is full speed) | 42.7 seconds | **42.2 seconds** |
| Load of one processor core, average | 53 % | **48 %** |
| The same, highest | 70 % | **64 %** |

- **You won't see it in the benchmark:** the usual core already runs at about full speed. This one does the same work with less of the processor. That leaves room for a lower clock, for the battery, or for heavier Super FX games.
- The gain is smaller than calculated. The check number was right in both runs (`DB2A72D6`).
- Saved states work, also from the usual core to this one and back. Nobody has listened to the sound yet.
- These runs were made with our own system. Other firmwares are untested, see the [main page](../../README.md).

**Version 4 of the benchmark, the newest one** (2026-12-27): full speed with this core, 60 pictures a second in every scene, right check number `88CE65BD`. Busiest thread: **46 % of a processor core**, against 56 % for the Snes9x build that comes with NextUI.

### On a computer

By calculation, load as a share of one processor core at 1512 MHz. **These numbers are calculated, not measured.**

| Scene | Original, typical | This core, typical | Original, heavy pictures | This core, heavy pictures |
|---|---|---|---|---|
| FLIGHT | 74 % | **58 %** | 74 % | **58 %** |
| RACE | 60 % | **48 %** | 69 % | **52 %** |
| CROWD | 71 % | **56 %** | 71 % | **57 %** |
| BATTLE | 26 % | **26 %** | 62 % | **44 %** |

- **Games without the Super FX chip gain almost nothing,** about 2 % of a processor core.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,300 pictures and the sound were exactly the same as from the original core, with the right check number `DB2A72D6`.
- Version 3 of the benchmark, which is heavier and newer than these numbers, showed its right check number `EF4803C0` in this core too, on a computer.
- Saved states work in a fresh start, also those of the original core. Pictures and sound after that were the same as without a stop.
- 660,000 random programs for the Super FX chip gave the same results in the old and the new loop.
- No bought game was tried.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Super FX chip:** the loop that runs its programs keeps its state in the registers of the processor and jumps from one instruction straight to the next. The results are the same.
- **One piece:** the whole core is compiled together.

## Install in RetroArch

1. Unpack the download.
2. Copy `snes9x_h700_libretro.so` to the folder of RetroArch's cores and `snes9x_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Super Nintendo (Snes9x for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS is needed. Only games of the add-ons Satellaview and Sufami Turbo need a system file (`BS-X.bin`, `STBIOS.bin`), which isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/snes9x_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

**No commercial use.** The license of Snes9x allows it for personal use only and forbids to charge money for it, to put it into commercial game bundles, or to promote a product with it. So this core **may not be bundled with anything that is sold**. The same holds for our changes. Text: [LICENSE](LICENSE). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Snes9x. Please don't report problems with it to them.
