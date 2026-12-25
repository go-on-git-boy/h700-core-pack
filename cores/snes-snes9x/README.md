# Super Nintendo: Snes9x for the H700

[Snes9x](https://github.com/libretro/snes9x) by the Snes9x team (Gary Henderson, Jerremy Koot, BearOso, OV2 and many others, all named in the license) and the libretro team, at commit
`af870e0e46e02c64818d02db221040cc06d4aafc`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-snes-snes9x-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC**

## Results

Everything here is for the [SNES Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/snes), version 2. It uses the Super FX chip, a second processor in the cartridges of games such as Star Fox or Yoshi's Island.

**This core won't look faster in the benchmark.** The usual Snes9x core already runs it at about full speed on the RG35XX SP: 42.4 seconds instead of 42, with at most 72 % of one processor core. This one does the same work with less of the processor. That leaves room for a lower clock, for the battery, or for heavier Super FX games.

By calculation, load as a share of one processor core at 1512 MHz. **These numbers are calculated, not measured.**

| Scene | Original, typical | This core, typical | Original, heavy pictures | This core, heavy pictures |
|---|---|---|---|---|
| FLIGHT | 74 % | **58 %** | 74 % | **58 %** |
| RACE | 60 % | **48 %** | 69 % | **52 %** |
| CROWD | 71 % | **56 %** | 71 % | **57 %** |
| BATTLE | 26 % | **26 %** | 62 % | **44 %** |

- **Games without the Super FX chip gain almost nothing,** about 2 % of a processor core.
- **It hasn't run on the handheld yet.**
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,300 pictures and the sound were exactly the same as from the original core, with the right check number `DB2A72D6`.
- Version 3 of the benchmark, which is heavier and newer than these numbers, showed its right check number `EF4803C0` in this core too, on a computer.
- Saved states work in a fresh start, also those of the original core. Pictures and sound after that were the same as without a stop.
- 660,000 random programs for the Super FX chip gave the same results in the old and the new loop.
- No bought game was tried.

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

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/snes9x_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

**No commercial use.** The license of Snes9x allows it for personal use only and forbids to charge money for it, to put it into commercial game bundles, or to promote a product with it. So this core **may not be bundled with anything that is sold**. The same holds for our changes. Text: [LICENSE](LICENSE). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Snes9x. Please don't report problems with it to them.
