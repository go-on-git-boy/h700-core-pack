# BBC Micro: b2, PurCore build (PBBC)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[b2](https://github.com/zoltanvb/b2-libretro) by Tom Seddon and Zoltan Balogh, at commit
`13a9eb9d3c1edf84c0af79f009050a3a9a3a0a09`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The original source and every finished core of it contain system programs that belong to Acorn and others. So we publish only our changes. If you build the core, the result contains those programs and may not be passed on.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 100 % speed.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 65 | **76** | **74** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 10 | 10 | 10 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 4 | 11 | 10 |
| Battery, up to 15 | 6 | 10 | 9 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Saved states. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

[BBC Micro Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/bbc), on the handheld: **100 % speed** in version 2, with at most 56 % of one processor core, and the right check number (`DC1A3D20`). In version 1, which is easier, 100 % too, with 51 to 56 % (`CD85D415`).

Pictures of version 1:

| Scene | Pictures a second (lowest) in the computer's own time |
|---|---|
| FLIGHT | 6.2 (6) |
| RACE | 10.0 (10) |
| CROWD | 25.0 (25) |
| BATTLE | 7.1 (7) |

The few pictures are what a BBC Micro can draw. The original core wasn't measured on the handheld. **By an older calculation, which came out too low,** it needs 94 % of a processor core, and this one 38 to 43 %.

A clean build of what is here ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `DC1A3D20`.

A build made from what is here, byte for byte the same, ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Whole machine:** chips that have nothing to do are skipped, and the picture is put together faster.
- **Sound, different from the original on purpose:** it plays at one even volume.
- **Saved states:** the core now says that it has none. The original claimed to have them, but they didn't work.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No other file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/b2_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-3.0 ([text](LICENSE)).

This isn't a release by the makers of b2. Please don't report problems with it to them.
