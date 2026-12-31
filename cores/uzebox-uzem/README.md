# Uzebox: Uzem, PurCore build (PUZEBOX)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Uzem](https://github.com/libretro/libretro-uzem) by David Etherton, Eric Anderton, Alec Bourque (Uze), Filipe Rinaldi, Sandor Zsuga (Jubatian), Matt Pandina (Artcfox), Torsten Paul and the libretro team, at commit
`d991ee94547c8294abc1c4cb73d63116aa58b5bc`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-uzebox-uzem-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 47 % of one processor core. By calculation the original is too heavy for the handheld.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 35 | **86** | **80** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 15 | 15 | 15 |
| Speed, up to 25 | 0 | 25 | 24 |
| Stutter, up to 15 | 0 | 14 | 11 |
| Battery, up to 15 | 0 | 12 | 10 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: No other game tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**On an RG35XX SP:** full speed in the whole benchmark, 42.7 seconds instead of 42.0, with at most 47 % of one processor core, and the right check number (`F5B428C4`). The time was taken from pictures of the screen, to about half a second. The original core wasn't measured there. The sound output was running, but nobody has listened to it yet.

By calculation, not measured: load in the [Uzebox Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/uzebox), as a share of one processor core at 1512 MHz:

| | Average | Slowest pictures |
|---|---|---|
| Original | 148 % | 149 % |
| This core | **34 %** | **34 %** |

- Above 100 % the handheld can't keep up. The emulated processor always has the same amount of work, so the load is about the same in every scene we calculated.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,300 pictures and the sound were exactly the same as from the original core. Random test programs also ended the same way, but 7 of the processor's 86 kinds of instructions didn't come up in them. Other Uzebox games weren't tried.
- **Saved states made with the original core weren't tried.** Saves inside a game are not affected.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Emulated processor:** runs of instructions go through a new, faster loop that works out flags and picture points only when they are needed. Everything that touches the hardware, and interrupts, still goes through the original code.

## Install in RetroArch

1. Unpack the download.
2. Copy `uzem_h700_libretro.so` to the folder of RetroArch's cores and `uzem_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Uzebox (Uzem for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens `.uze` files. No other files are needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/uzem_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: MIT ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Uzem. Please don't report problems with it to them.
