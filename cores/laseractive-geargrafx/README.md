# Pioneer LaserActive: Geargrafx, PurCore build (PLASER)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Geargrafx](https://github.com/drhelius/Geargrafx) by Nacho Sanchez (drhelius) and contributors, at commit
`3765098406325e72218d2ae88f524bb67f694e8c`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-laseractive-geargrafx-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** By calculation 86 % of a processor core instead of 233 % in one scene. **Not run on the handheld yet.**

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 35 | **70** | **–** |
| Runs, up to 10 | 10 | 10 | – |
| Faults, up to 15 | 15 | 15 | – |
| Speed, up to 25 | 0 | 25 | – |
| Stutter, up to 15 | 0 | 4 | – |
| Battery, up to 15 | 0 | 6 | – |
| Accuracy, up to 20 | 10 | 10 | – |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. It has no number there yet.

Still to gain: Not run on the handheld yet. Little room. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**It ran on an RG35XX SP at full speed** (2026-12-28). By calculation, load in FLIGHT of the [LaserActive Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/laseractive) on one processor core at 1512 MHz, for the busiest thread: **86 % instead of 233 %**. The other three scenes stayed below 98 % in an earlier build of the change and weren't measured one by one in this one. So there may be little room.

- 2,900 pictures and their sound were the same as from the original source.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `A817A8F2`.
- **No bought LaserDisc or CD game was tried.** Nobody has listened to the sound.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Picture:** the colors of a row are worked out several at a time (NEON).
- **A second thread** puts the lines together while the console's processor goes on.
- **LaserDisc player:** less work for each picture.

## Install in RetroArch

1. Unpack the download.
2. Copy `geargrafx_h700_libretro.so` to the folder of RetroArch's cores and `geargrafx_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Pioneer LaserActive (Geargrafx for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

A LaserActive game needs the start file of the NEC pack (`pac-n10.bin` or another, see the core info) in the system folder. It isn't included. The download of our benchmark brings its own free one.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/geargrafx_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-3.0 ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Geargrafx. Please don't report problems with it to them.
