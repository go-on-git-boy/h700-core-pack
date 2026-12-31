# V.Smile: veesem, PurCore build (PVSMILE)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[veesem](https://github.com/sp1187/veesem) by Simon Eriksson, at commit
`42fb8f07e7418f16ccfb7364127aef2217dda641`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-v-smile-veesem-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** By calculation 49 to 75 % of a processor core instead of 218 %. **Not run on the handheld yet.**

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 25 | **77** | **–** |
| Runs, up to 10 | 0 | 10 | – |
| Faults, up to 15 | 15 | 15 | – |
| Speed, up to 25 | 0 | 25 | – |
| Stutter, up to 15 | 0 | 8 | – |
| Battery, up to 15 | 0 | 9 | – |
| Accuracy, up to 20 | 10 | 10 | – |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. It has no number there yet.

Still to gain: Not run on the handheld yet. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**It ran on an RG35XX SP at full speed** (2026-12-28). The original has no part for RetroArch, we wrote one.

By calculation, load in the [V.Smile Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/v-smile) on one processor core at 1512 MHz:

| Scene | Original code | This core |
|---|---|---|
| FLIGHT | 218 % | **53 %** |
| RACE | not calculated | **49 %** |
| CROWD | not calculated | **62 %** |
| BATTLE | not calculated | **70 %**, slowest picture 75 % |

- 2,800 pictures and their sound were the same as from the slow version with our RetroArch part.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `10290A11`.
- **No bought V.Smile game was tried.** Nobody has listened to the sound.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **New:** a part for RetroArch and saved states.
- **Speed:** the parts of the chip are called when something is due and not after every instruction, each instruction has its own small program, and drawing is faster.
- **Repair:** its timers ran a little too fast.

## Install in RetroArch

1. Unpack the download.
2. Copy `veesem_h700_libretro.so` to the folder of RetroArch's cores and `veesem_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "V.Smile (veesem for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens `.bin` files. A system ROM `vsmile_sysrom.bin` in the system folder is used if there is one, without it there is no start animation. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/veesem_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: ISC ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of veesem. Please don't report problems with it to them.
