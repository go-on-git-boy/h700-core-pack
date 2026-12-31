# Philips CD-i: CDi 2015, PurCore build (PCDI)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[CDi 2015](https://github.com/libretro/mame2015-libretro) by Nicola Salmoria, the MAME team and the libretro team, at commit
`7adbf440d5f554097f58f8c6ebb673adc4320a31`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-cdi-mame2015-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 98 % speed with at most 61 % of one processor core. By calculation the original is too heavy for the handheld. Starts in NextUI's own player, where the original crashes. **No commercial use.**

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 15 | **76** | **72** |
| Runs, up to 10 | 0 | 10 | 10 |
| Faults, up to 15 | 5 | 10 | 10 |
| Speed, up to 25 | 0 | 25 | 24 |
| Stutter, up to 15 | 0 | 11 | 9 |
| Battery, up to 15 | 0 | 10 | 9 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Digital Video discs. No other program tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**On an RG35XX SP:** 98 % speed in the whole benchmark, 46.7 seconds instead of 45.7, with at most 61 % of one processor core, and the right check number (`9A7DF210`). The time was taken from pictures of the screen, to about half a second. The original core wasn't measured there. The sound output was running, but nobody has listened to it yet.

By calculation, not measured: load in the [CD-i Engine Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/cdi), as a share of one processor core at 1512 MHz, with 8 to 12 pictures of each scene:

| Scene | Original | This core |
|---|---|---|
| FLIGHT | 149 % | **52 %** |
| RACE | 150 % | **52 %** |
| CROWD | 152 % | **54 %** |
| BATTLE | 152 % | **54 %** |

- Above 100 % the handheld can't keep up.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,400 pictures and the sound were exactly the same as from the original core, and the check number was right.
- The new drawing code also gave the same result as the old one for 140,000 random picture lines.
- **No CD-i game that was sold on a disc has been tried.** Digital video discs don't work, as in the original core.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Picture chip:** the original works out 768 points for each line, one at a time, although only every second one is shown. This core works out only the 384 shown ones, and mixes the two layers of the picture 16 points at a time.
- **Emulated processor:** a check that is made for every instruction no longer calls a function.
- **Repair:** the original core crashes at the start in NextUI's own player. This one starts there. We saw this in NextUI's player on a computer.
- **Repair:** loading a saved state in a new session could end the original core, because the state left out the sound chip's memory. That memory is saved now. **States made with the original core don't load in this one.**

## Install in RetroArch

1. Unpack the download.
2. Copy `cdi2015_h700_libretro.so` to the folder of RetroArch's cores and `cdi2015_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Philips CD-i (CDi 2015 for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens `.chd` files. Games also need the console's own system file `cdimono1.zip` in the system folder, which isn't included. Our benchmark brings a start file of its own under that name. Never replace a real one with it.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/cdi2015_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

**No commercial use.** The license of MAME 2015, which this core is made from, says that it may not be sold, nor used in a commercial product or activity. So this core **may not be bundled with anything that is sold**. The same holds for our changes. Text: [LICENSE](LICENSE).

The license also asks for the complete source beside a changed version. It is here: [h700-cdi-mame2015-1-source.tar.xz](../../downloads/h700-cdi-mame2015-1-source.tar.xz) (6.6 MB). Its own `cores/cdi-mame2015/build.sh` builds the same file as in the download. This software is based in part on the work of the Independent JPEG Group. Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of CDi 2015. Please don't report problems with it to them.
