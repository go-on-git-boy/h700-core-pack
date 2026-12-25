# Philips P2000T: M2000 for the H700

[All cores](../../README.md) · [Results](../../RESULTS.md)

[M2000](https://github.com/p2000t/M2000) by Marcel de Kogel and the M2000 team, at commit
`dd0e04b12526e79ffd4dec27ba8969f36a627e9d`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The source and every finished core of it contain the start program and the BASIC of the P2000T, which belong to others. So we publish only our changes. If you build the core, the result contains those programs and may not be passed on.

**Tested on: PC only**

<!-- score -->
**In short:** Not faster, but it calculates right: the original shows a wrong check number in our benchmark. It needs about 2 % of a processor core, by calculation.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 80 | **85** | **–** |
| Runs, up to 10 | 10 | 10 | – |
| Faults, up to 15 | 10 | 15 | – |
| Speed, up to 25 | 25 | 25 | – |
| Stutter, up to 15 | 15 | 15 | – |
| Battery, up to 15 | 15 | 15 | – |
| Accuracy, up to 20 | 5 | 5 | – |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. It hasn't run there yet.

Still to gain: Not run on the handheld yet. No other program tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**This core isn't faster than the original, it calculates right.** In the [P2000T Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/p2000t), version 2, the original shows `88A5B68E` and "NOT AS IT SHOULD BE". This one shows `7A478053`, "as it should be".

- Both ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), built with the script here. The pictures a second are the same.
- It needs about 2 % of one processor core. That is calculated, not measured.
- No other P2000T program was tried, and nobody has listened to the sound.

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
