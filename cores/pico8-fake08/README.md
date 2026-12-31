# PICO-8: FAKE-08, PurCore build (PP8)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[FAKE-08](https://github.com/jtothebell/fake-08) by jtothebell and contributors, with z8lua and zepto8 by Sam Hocevar, at commit
`814991a2571ad3970e386cef48f3b148aa1c27b9`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-pico8-fake08-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 99 % speed in version 2 of our benchmark, the usual core 76 %. Saved states bring the game back, which they never do in the usual core.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 56 | **82** | **84** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 3 | 13 | 13 |
| Speed, up to 25 | 20 | 25 | 25 |
| Stutter, up to 15 | 0 | 9 | 12 |
| Battery, up to 15 | 10 | 12 | 11 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Processor use. Other PICO-8 games not tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [PICO-8 Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/pico8), version 2.

### This version, on an RG35XX SP

| | Usual FAKE-08 core | Version before | This version |
|---|---|---|---|
| Time for the whole run (42 seconds is full speed) | 55.1 seconds | 42.7 seconds | **42.2 seconds** |
| Speed | 76 % | 98 % | **99 %** |
| Highest load of one processor core | 57 % | 47 % | **46 %**, 37 % on average |

- Saving and loading a state, continuing after the game had been closed completely, and "Restart" work now.
- The check number was right (`E079A451`), and no scene lost a picture.
- These runs were made with our own system. Other firmwares are untested, see the [main page](../../README.md).

### This version, on a computer

**Saved states work now.** It draws the same as the version before and needs as much of the processor.

By calculation, average load at three places of the run, as a share of one processor core at 1512 MHz. **These numbers are calculated, not measured.**

| Place | Original | This core |
|---|---|---|
| FLIGHT, from picture 300 | 73 % | **33 %** |
| RACE, from picture 900 | 41 % | **20 %** |
| CROWD, from picture 1,800 | 45 % | **23 %** |

- All 3,300 pictures and the sound of the benchmark were the same as from the version before, and there the same as from the original core. For this comparison both were built so that they always wait for a step to finish.
- States saved at two places of the benchmark (pictures 700 and 1,500) were loaded in a fresh start. Every picture after that was the same as without a stop. The noise in the sound can differ a little, because it is made of random numbers.
- The core was also tested with states of 150 random programs, a program that uses many parts of the language, and a game of two carts. 39 damaged states were all refused.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `E079A451`, also after a restart in the middle.
- 150 random test programs, with sums, loops, tables and texts, gave the same pictures and values as the original, apart from the repair of `cos` below.
- **Not tried:** other PICO-8 games and the option for double size.

<details>
<summary><b>Version before, on an RG35XX SP</b></summary>

| | Usual FAKE-08 core | Version before |
|---|---|---|
| Time for the whole run (42 seconds is full speed) | 55.1 seconds | **42.7 seconds** |
| Speed | 76 % | **98 %** |
| Highest load of one processor core | 57 % | 47 % |

- The check number was right (`E079A451`). "Restart" started the same game again. Saved states didn't bring a game back there, which is repaired now.
- The usual core used only about half of a processor core and was slow all the same: a game with 30 pictures a second does all its work in every second call, and that call took too long.
- These runs were made with our own system. Other firmwares are untested, see the [main page](../../README.md).

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

</details>

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Program interpreter:** the original compiles it without any optimisation, because loops broke with it. The sums behind that are written safely now, and the optimisation is on. It also jumps from one instruction straight to the next.
- **A thread of its own:** if a step of the game isn't finished in time, the picture before stays on the screen and the new one comes 1/60 of a second later. The sound goes on. While a step is fast, nothing comes later than before.
- **Repair, saved states:** in the original they don't hold the game itself, so nothing comes back. Now they hold the whole game, its sound and the pause menu, and can be loaded in a fresh start. **States of other FAKE-08 versions are refused,** because there is no game in them. A game that needs more than 2 MB in a state can't be saved. The core reports that.
- **Repair, "Restart":** it starts the same game again. In the original it ended on the start page of FAKE-08.
- **Repair, `cos(0)` and `cos(1)`:** the original read past the end of a table, so the result could be wrong.

## Install in RetroArch

1. Unpack the download.
2. Copy `fake08_h700_libretro.so` to the folder of RetroArch's cores and `fake08_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "PICO-8 (FAKE-08 for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No other file is needed. It opens `.p8` and `.p8.png` files. This core isn't made or approved by Lexaloffle, the makers of PICO-8.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/fake08_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: MIT ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of FAKE-08. Please don't report problems with it to them.
