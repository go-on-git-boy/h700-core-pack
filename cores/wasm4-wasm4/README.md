# WASM-4: WASM-4, PurCore build (PWASM4)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[WASM-4](https://github.com/aduros/wasm4) by Bruno Garcia and contributors, with wasm3 by Steven Massey, Volodymyr Shymanskyy and contributors, at commit
`a79314df03c7c859239f81a3958152c09c3aeaf9`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-wasm4-wasm4-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed on the handheld, 14 % of a processor core on average. By calculation the original needs 87 % in the first scene, this one 14 %. One of 151 free games shows other pictures.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 72 | **87** | **at least 73** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 15 | 15 | 15 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 6 | 15 | – |
| Battery, up to 15 | 6 | 13 | 14 |
| Accuracy, up to 20 | 10 | 9 | 9 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. "At least": a part wasn't measured and got no points.

Still to gain: One free game shows other pictures. No random tests. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**On an RG35XX SP:** full speed in the whole benchmark, 42.3 seconds instead of 42.0, and the right check number (`1EAA5705`). Load of one processor core: 14 % on average, up to 33 % of the clock at that moment. The time was taken from pictures of the screen, to about half a second. The original core wasn't measured there. Nobody has listened to the sound.

By calculation, not measured: load in the [WASM-4 Engine Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/wasm4), as a share of one processor core at 1512 MHz. The second number is the slowest picture. The original was calculated only for FLIGHT.

| Scene | Original | This core |
|---|---|---|
| FLIGHT | 87 / 87 % | **14 / 15 %** |
| RACE | not calculated | **19 / 20 %** |
| CROWD | not calculated | **15 / 15 %** |
| BATTLE | not calculated | **21 / 22 %** |

- **151 free games of the WASM-4 site were run in the original and in this core** with the same button presses, up to 561 pictures each. 148 have the same pictures in every picture that both runs reached.
- **One game is different:** fools-paradise shows 30 of 121 pictures differently. We don't know why. tankle and tankle-adventure start in neither core here.
- The sound was the same in 134 games. In most others the runs were cut off at different points, so their sound can't be compared.
- No random test programs were made for this core.
- **No bought game was tried.**

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Games run as ARM code:** the part of the emulator that reads a game's WebAssembly program (wasm3) translates it to ARM code.

## Install in RetroArch

1. Unpack the download.
2. Copy `wasm4_h700_libretro.so` to the folder of RetroArch's cores and `wasm4_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "WASM-4 (WASM-4 for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens `.wasm` files. No other files are needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/wasm4_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: ISC ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of WASM-4. Please don't report problems with it to them.
