# P/ECE: piece-emu, PurCore build (PPIECE)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[piece-emu](https://github.com/autch/piece-emu) by Autch, at commit
`7396eafbacb71ff30ee3ddfe9d22177d9bbbfc94`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-p-ece-piece-emu-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 24 % of one processor core. By calculation the original is too heavy for the handheld. Starts in NextUI's own player, where the original crashes.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 34 | **81** | **83** |
| Runs, up to 10 | 0 | 10 | 10 |
| Faults, up to 15 | 10 | 10 | 10 |
| Speed, up to 25 | 11 | 25 | 25 |
| Stutter, up to 15 | 0 | 14 | 15 |
| Battery, up to 15 | 3 | 12 | 13 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Saved states. No other program tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**On an RG35XX SP:** full speed in the whole benchmark, 42.3 seconds instead of 42.0, with at most 24 % of one processor core, and the right check number (`54BA6B7B`). The time was taken from pictures of the screen, to about half a second. The original core wasn't measured there. The sound output was running, but nobody has listened to it yet.

By calculation, not measured: load in the [P/ECE Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/p-ece), as a share of one processor core at 1512 MHz:

| Part of the run | Average | Slowest pictures |
|---|---|---|
| Original | 118 % | 119 % |
| This core, from picture 700 on | **32 %** | **32 %** |
| This core, from picture 1,500 on | **23 %** | **32 %** |
| This core, from picture 2,300 on | **21 %** | **21 %** |

- Above 100 % the handheld can't keep up.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,360 pictures and the sound were exactly the same as from the original core, and the check number was right. The console has a calendar clock, so both cores got the same fixed time for this.
- Random test programs with 1.4 million instructions also ended the same way. The instruction `mac` and a few rare ones didn't come up in them. Other P/ECE programs weren't tried.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Emulated processor:** the common instructions run in one loop that reads the program and its data straight from the memory. Everything else, such as the hardware and interrupts, still goes through the original code.
- **Repair:** the original core crashes at the start in NextUI's own player. This one starts there. We saw this in NextUI's player on a computer.

## Install in RetroArch

1. Unpack the download.
2. Copy `piece_h700_libretro.so` to the folder of RetroArch's cores and `piece_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "P/ECE (piece-emu for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens `.pfi` files, which hold the console's whole memory with its system. No other files are needed. This emulator has no saved states.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/piece_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: MIT ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of piece-emu. Please don't report problems with it to them.
