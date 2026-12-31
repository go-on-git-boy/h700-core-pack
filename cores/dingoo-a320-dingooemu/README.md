# Dingoo A320: DingooEmu, PurCore build (PDINGOO)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[DingooEmu](https://github.com/AloysHF/DingooEmu) by Aloys (AloysHF), at commit
`c0b994fa64c53bf66cc0beffe3dc1cbcbc25602f`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-dingoo-a320-dingooemu-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 30 % of one processor core. By calculation the original is too heavy for the handheld.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 71 | **87** | **88** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 15 | 13 | 13 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 0 | 13 | 14 |
| Battery, up to 15 | 8 | 13 | 13 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: The one known difference. No sold game tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**On an RG35XX SP:** full speed in version 2 of the benchmark, 42.3 seconds instead of 42.0, with at most 30 % of one processor core, and the right check number (`13BCAE70`). The time was taken from pictures of the screen, to about half a second. The original core wasn't measured there. The sound output was running, but nobody has listened to it yet.

By calculation, not measured: load in the [Dingoo A320 Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/dingoo-a320), version 1, as a share of one processor core at 1512 MHz, with 20 pictures of each scene:

| Scene | Original, average | Original, slowest picture | This core, average | This core, slowest picture |
|---|---|---|---|---|
| FLIGHT | 88 % | 389 % | **11 %** | **28 %** |
| RACE | 58 % | 219 % | **13 %** | **41 %** |
| CROWD | not calculated | not calculated | **11 %** | **30 %** |
| BATTLE | not calculated | not calculated | **15 %** | **40 %** |

With version 2 of the benchmark, which is about twice as hard, this core needs 21, 22, 19 and 26 % on average (FLIGHT, RACE, CROWD, BATTLE), and 38 % for the slowest picture. That is calculated too. Version 2 also ran whole in it on a computer, with the right check number `13BCAE70`.

- Above 100 % the handheld can't keep up. Version 1 shows a new picture only in every third 60th of a second, so the slowest pictures decide.
- A clean build of what is here (the same file as in the download) ran version 1 of the benchmark whole on a computer, as ARM code in a simulated processor (qemu). All 3,000 pictures and the sound were exactly the same as from the original core, and the check number was right.
- 1,800 random test programs ended exactly as in the emulator's own slow and exact mode. The test is part of the patch.
- **No Dingoo game that was sold has been tried,** and no program for the Gemei X760+ or A330.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Emulated processor:** a new translator turns the Dingoo's program into ARM code. It writes the code itself, which takes much less time than the original way, keeps the most used values in the real processor's registers, and needs fewer steps to reach the memory.
- It works only on 64-bit ARM with Linux. Everywhere else the core works as the original. The part for the Gemei A330, which has another processor, is unchanged.
- **Known difference:** a faulty program that uses certain addresses that don't exist isn't stopped with an error, but reaches the normal memory.

## Install in RetroArch

1. Unpack the download.
2. Copy `dingooemu_h700_libretro.so` to the folder of RetroArch's cores and `dingooemu_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Dingoo A320 (DingooEmu for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens `.app` files, and `.cc`, `.c2m`, `.c2s` and `.c3s` files for the Gemei handhelds. No other files are needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/dingooemu_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: BSD 3-Clause ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of DingooEmu. Please don't report problems with it to them.
