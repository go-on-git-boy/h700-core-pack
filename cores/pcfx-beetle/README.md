# NEC PC-FX: Beetle PC-FX, PurCore build (PPCFX)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Beetle PC-FX](https://github.com/libretro/beetle-pcfx-libretro) by the Mednafen team and the libretro contributors, at commit
`c1650bad5fbdcc3c3ccd45e29e3983e1ccf16cff`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-pcfx-beetle-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 98 % speed.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 42 | **73** | **69** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 8 | 15 | 13 |
| Speed, up to 25 | 11 | 25 | 24 |
| Stutter, up to 15 | 0 | 6 | 5 |
| Battery, up to 15 | 3 | 7 | 7 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Processor use. The thin strips in CROWD. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [PC-FX Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/pcfx), version 2.

### This version, on an RG35XX SP

**98 % speed:** 42.7 seconds instead of 42.0, with at most 89 % of one processor core, and the right check number (`969C429F`). The time was taken from pictures of the screen, to about half a second. The sound output was running, but nobody has listened to it yet.

### This version, on a computer

By calculation, load of the busiest processor core as a share of one core at 1512 MHz: the average, then the slowest of 10 pictures. **These numbers are calculated, not measured.**

| Scene | Version before | This version |
|---|---|---|
| FLIGHT | 84 / 86 % | **76 / 79 %** |
| RACE | 74 / 75 % | **65 / 67 %** |
| CROWD | 92 / 93 % | **83 / 85 %** |
| BATTLE | 74 / 105 % | **61 / 73 %** |

- Two other cores need 3 to 4 % each.
- All 3,160 pictures and the sound were exactly the same as from the version before.
- No PC-FX game that was sold has been tried with this version.

<details>
<summary><b>Version before, on an RG35XX SP</b></summary>

It ran at **97 to 99 % speed** in every scene, with 57 to 95 % of one processor core, and the right check number (`969C429F`).

| Scene | Pictures a second (lowest) in the console's own time |
|---|---|
| FLIGHT | 30.0 (30) |
| RACE | 30.0 (30) |
| CROWD | 30.0 (30) |
| BATTLE | 15.0 (15) |

- Some figures in the scene CROWD showed thin horizontal strips on the handheld. We don't know yet if the emulator or the screenshot did that.
- The original core wasn't measured on the handheld. **By an older calculation, which came out too low,** for version 1 of the benchmark, it needs 87 to 100 % of a processor core, and the version before 63 to 77 %.

</details>

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `969C429F`.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Picture:** layers are mixed with the processor's vector unit, and the turning background is drawn faster.
- **Picture memory:** while a game writes a picture into the memory of the graphics chip KING, the other chips no longer catch up after every small piece, only when something is due.
- **Processor:** loops in which a game only waits are skipped.
- **Sound:** faster mixing. It differs from the original by at most 1 step of 32768. The last step, the filter down to 44.1 kHz, is shared with two other processor cores.
- **Two faults fixed:** without `pcfx.rom` the core no longer crashes, and after a reset all rows of the characters are decoded.

## Install in RetroArch

1. Unpack the download.
2. Copy `mednafen_pcfx_h700_libretro.so` to the folder of RetroArch's cores and `mednafen_pcfx_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "NEC PC-FX (Beetle PC-FX for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The console's own `pcfx.rom` is needed in the system folder. It isn't included, and you can't get it here. For our benchmark, the small start file in its download is enough.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/mednafen_pcfx_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Beetle PC-FX. Please don't report problems with it to them.
