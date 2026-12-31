# Philips P2000T: M2000, PurCore build (PP2000T)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[M2000](https://github.com/p2000t/M2000) by Marcel de Kogel and the M2000 team, at commit
`dd0e04b12526e79ffd4dec27ba8969f36a627e9d`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The source and every finished core of it contain the start program and the BASIC of the P2000T, which belong to others. So we publish only our changes. If you build the core, the result contains those programs and may not be passed on.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 12 % of one processor core. Not faster than the original, but it calculates right: the original shows a wrong check number in our benchmark.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 80 | **85** | **84** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 10 | 15 | 15 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 15 | 15 | 15 |
| Battery, up to 15 | 15 | 15 | 14 |
| Accuracy, up to 20 | 5 | 5 | 5 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: No other program tried. Saved states not tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**This core isn't faster than the original, it calculates right.** In the [P2000T Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/p2000t), version 2, the original shows `88A5B68E` and "NOT AS IT SHOULD BE". This one shows `7A478053`, "as it should be".

- **On an RG35XX SP it ran at full speed:** 41.7 seconds instead of 42.0, with the right check number and at most 12 % of one processor core, 9 % on average. That was another build with the same fix, not one from the script here. The original wasn't run there.
- Original and repaired core both ran the whole benchmark on a computer too, as ARM code in a simulated processor (qemu), built with the script here. The pictures a second are the same.
- No other P2000T program was tried, and nobody has listened to the sound.

A build made from what is here, byte for byte the same, ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Subtracting and comparing:** the emulated processor worked out one of its marks, the overflow flag, from the wrong number. So a program that compares numbers with a sign could go the wrong way. Four lines are changed.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

It opens `.cas` files. No other file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/m2000_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-3.0 ([text](LICENSE)).

This isn't a release by the makers of M2000. Please don't report problems with it to them.
