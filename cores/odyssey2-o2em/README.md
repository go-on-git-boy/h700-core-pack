# Odyssey 2 and Videopac+: O2EM, PurCore build of the usual core (PODYSSEY)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[O2EM](https://github.com/libretro/libretro-o2em) by Daniel Boris, André de la Rocha and Arlindo M. de Oliveira, at commit
`14629e951febf3ff15d3ecb47cc8b4d010e8f535`, unchanged.

**[Download](../../downloads/h700-odyssey2-o2em-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 19 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **89** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 15 |
| Battery, up to 15 | 14 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Odyssey 2](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/odyssey2) | **42.1** seconds, full speed is 42.0 | up to 14 %<br>12 % on average |
| [Videopac+ G7400](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/videopac-plus) | **42.3** seconds, full speed is 42.0 | up to 19 %<br>17 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `31336CB1`.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmarks with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart", and leaving and going on later all worked on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `o2em_h700_libretro.so` to the folder of RetroArch's cores and `o2em_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Odyssey 2 and Videopac+ (O2EM for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**This file needs glibc 2.33 or newer.** On an older system, build it yourself: the build below only needs 2.27.

The core needs `o2rom.bin` in the system folder, and `g7400.bin` for the Videopac+. They aren't included. Our benchmarks ran with small start programs of our own. For the Videopac+ set the core option for the console to G7400.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/o2em_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

Artistic License ([text](LICENSE)).

This isn't a release by the makers of O2EM. Please don't report problems with it to them.
