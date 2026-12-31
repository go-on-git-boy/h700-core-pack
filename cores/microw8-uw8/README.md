# MicroW8: uw8, PurCore build (PUW8)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[uw8](https://github.com/libretro/uw8-libretro) by Dennis Ranke (MicroW8) and the libretro team, with wasm3 by Steven Massey, Volodymyr Shymanskyy and contributors, at commit
`1a64f4bde9662cb3dc04214d2b9f8ead19c85f0a`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-microw8-uw8-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 74 % of one processor core in version 2 of our benchmark. By calculation the original is too heavy already in version 1.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 65 | **77** | **80** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 15 | 15 | 15 |
| Speed, up to 25 | 22 | 25 | 25 |
| Stutter, up to 15 | 0 | 5 | 8 |
| Battery, up to 15 | 5 | 9 | 9 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Slowest pictures. No other game tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**On an RG35XX SP:** full speed in version 1 of the benchmark, 42.2 seconds instead of 42.0, with at most 33 % of one processor core, and the right check number (`4C48F2C6`). Version 2, which is about twice as hard, ran at full speed too: 42.2 seconds, with at most 74 % and the right check number (`411AF5F0`). The time was taken from pictures of the screen, to about half a second. The original core wasn't measured there. The sound output was running, but nobody has listened to it yet.

By calculation, not measured: load in the [MicroW8 Engine Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/microw8), version 1, as a share of one processor core at 1512 MHz:

| Part of the run | Original, average | This core, average | Original, slowest pictures | This core, slowest pictures |
|---|---|---|---|---|
| from picture 700 on | 86 % | **18 %** | 86 % | **18 %** |
| from picture 1,500 on | 108 % | **23 %** | 111 % | **23 %** |
| from picture 2,300 on | not calculated | **35 %** | not calculated | **35 %** |

With version 2 of the benchmark, which is about twice as hard, this core needs 43, 61, 69 and 74 % on average (FLIGHT, RACE, CROWD, BATTLE), and 94 % for the slowest picture. That is calculated too. Version 2 also ran whole in it on a computer, with the right check number `411AF5F0`.

- Above 100 % the handheld can't keep up.
- A clean build of what is here (the same file as in the download) ran version 1 of the benchmark whole on a computer, as ARM code in a simulated processor (qemu). All 3,300 pictures and the sound were exactly the same as from the original core.
- 6,600 small random test programs ended with the same results, memory and errors as in the original. Other MicroW8 games weren't tried.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Games run as ARM code:** the original reads a game's WebAssembly program step by step. This core translates it to ARM code when the game is loaded. Calls, copies of whole blocks and a few rare instructions still go the original way.
- Accesses outside of a game's memory and divisions by zero are left to the original code, which stops the game with an error as before.
- It works only on 64-bit ARM with Linux. On a system that doesn't let the core make new program code, everything runs as in the original.

## Install in RetroArch

1. Unpack the download.
2. Copy `uw8_h700_libretro.so` to the folder of RetroArch's cores and `uw8_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "MicroW8 (uw8 for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens `.uw8` files. No other files are needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/uw8_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: Unlicense, which puts it in the public domain ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of uw8. Please don't report problems with it to them.
