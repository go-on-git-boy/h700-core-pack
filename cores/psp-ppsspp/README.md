# PlayStation Portable: PPSSPP, PurCore build (PPSP)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PPSSPP](https://github.com/hrydgard/ppsspp) by Henrik Rydgård and contributors, at commit
`facf1f401c5fe1cf56c66463352c80ec1f2f7419`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-psp-ppsspp-3.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Score 978 of 1000 in version 4 of our benchmark (the original core 880).

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | – | **70** | **59** |
| Runs, up to 10 | – | 7 | 7 |
| Faults, up to 15 | – | 15 | 15 |
| Speed, up to 25 | – | 25 | 24 |
| Stutter, up to 15 | – | 8 | 3 |
| Battery, up to 15 | – | 6 | 1 |
| Accuracy, up to 20 | – | 9 | 9 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. The original has no fair number yet.

Still to gain: Processor use, and no room in the heaviest moments (98 % of a core). [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [PSP Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/psp). Its version 2 is much harder than version 1, so compare only numbers of the same version.

### This version, on an RG35XX SP

**Score 983 of 1000** in version 2 of the benchmark, and 979 in a second run, in which the load was measured too. The check number was right (`CDA7AD13`). In version 4 of the benchmark, the newest, it scored **978 of 1000** on 2026-12-28 (the original core 880). Those numbers can't be compared with the ones below.

| Scene | Speed | Version before |
|---|---|---|
| WORLD | **99 %** | 58 % |
| CROWD | 99 % | 99 % |
| EFFECTS | 99 % | 99 % |
| LOGIC | 98 % | 94 % |

- The busiest part took up to 98 % of one processor core.
- Pictures of WORLD from the handheld were compared with those of the version before at the same moments. Nothing is missing.
- The sound output was running, but nobody has listened to it yet.

### This version, on a computer

It is made for the scene WORLD, which was far too heavy in the version before. The version before sent about 1,900 drawing orders for each picture there, and the graphics driver needs time for every one. Drawing orders in the first 700 pictures of the benchmark (title page and start of WORLD): **424,752 before, 8,526 now.**

By calculation, load of the emulator in version 2 of the benchmark, as a share of one processor core at 1512 MHz.
**These numbers are calculated, not measured,** and the graphics chip isn't counted.

| Scene | Drawing part | Main part |
|---|---|---|
| WORLD, without "Join Draws" | 99 % | 86 % |
| WORLD | **15 %** | **73 %** |
| CROWD | 22 % | 74 % |
| EFFECTS | 21 % | 65 % |
| LOGIC | 31 % | 73 % |

- The whole benchmark gave the same 2,432 pictures with the option "Join Draws" on and off. So did 117 programs that draw, from PPSSPP's own tests (pspautotests).
- For the version before, 46 of 51 of those tests for processor and sound gave the same results as the original. The other 5 differ only because of "Fast Vector Math", see below, and are the same with it turned off.
- No real games were tried.

<details>
<summary><b>Version before, on an RG35XX SP</b></summary>

It scored **851 of 1000** in version 2 of the benchmark, and 838 in another run. The check number was right.

| Scene | Speed | Pictures a second (lowest) |
|---|---|---|
| WORLD | **58 %** | 34.5 (33) |
| CROWD | 99 % | 59.1 (57) |
| EFFECTS | 99 % | 59.1 (57) |
| LOGIC | 94 % | 56.1 (52) |

- The original core reached a score of 995 in the easier version 1. It wasn't measured with version 2, so we can't say how much faster ours is there.

</details>

The file in the download ran the whole benchmark (version 2) on a computer, as ARM code in a simulated processor (qemu), and had the right check number `CDA7AD13` in its memory. The drawing was left out in that run.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Drawing:** objects that differ only in their place are sent together, up to 24 in one drawing order. **New option "Join Draws", on from the start.** If a game draws something in the wrong place, turn it off in the core options and restart.
- **New option "Fast Vector Math", on from the start:** matrix math uses the handheld's own numbers instead of the PSP's exact rounding. **This is the one change that isn't exact:** the last digits differ from a real PSP. If a game or a replay goes wrong, turn it off in the core options and restart. Then the results are exact as before.
- **Models:** the points of models are unpacked two at a time, in an order that suits this processor.
- **Processor:** the translated code keeps more values in the processor's registers.
- **Sound:** the console's voices are mixed faster.

## Install in RetroArch

1. Unpack the download.
2. Copy `ppsspp_h700_libretro.so` to the folder of RetroArch's cores and `ppsspp_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "PlayStation Portable (PPSSPP for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It needs a program that offers OpenGL ES to cores. PPSSPP's own data files are needed in the folder `PPSSPP` of the system folder, as for the original core ([how to get them](https://docs.libretro.com/library/ppsspp/#bios)).

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/ppsspp_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later, with a part under GPL-3.0-or-later (libkirk) ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PPSSPP. Please don't report problems with it to them.
