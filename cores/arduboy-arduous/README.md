# Arduboy: Arduous for the H700

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Arduous](https://github.com/libretro/arduous) by James Roeder, Michel Pollet (simavr) and contributors, at commit
`831b83e67ad46e8c86b8165649ff81bc6fc6c157`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-arduboy-arduous-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 22 % of one processor core.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 33 | **91** | **91** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 10 | 15 | 15 |
| Speed, up to 25 | 0 | 25 | 25 |
| Stutter, up to 15 | 0 | 15 | 15 |
| Battery, up to 15 | 0 | 13 | 13 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: No other game tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

[Arduboy Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/arduboy) on the handheld: **full speed**, 59.5 pictures a second (99 %), with at most 22 % of one processor core, and the right check number (`58CD3FE7`).

| Scene | Pictures a second (lowest) in the console's own time |
|---|---|
| FLIGHT | 23.5 (22) |
| RACE | 29.5 (28) |
| CROWD | 30.0 (30) |
| BATTLE | 30.0 (30) |

These are the numbers that the benchmark has to show.

The original core wasn't measured on the handheld. **By an older calculation, which came out too low,** it needs 78 to 161 % of a processor core, and this one 9 to 17 %.

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `58CD3FE7`.

The file that ran on the handheld was an earlier build from the same patch, which also wrote its speed into a log. The download is a fresh, clean build without that and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Processor:** a faster way through the console's instructions, tested against the original with 9,200 random programs.
- **Sound, different from the original on purpose:** all of the sound is sent. The original sends only half of it.

## Install in RetroArch

1. Unpack the download.
2. Copy `arduous_h700_libretro.so` to the folder of RetroArch's cores and `arduous_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Arduboy (Arduous for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No other file is needed. It opens `.hex` files.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/arduous_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-3.0 ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Arduous. Please don't report problems with it to them.
