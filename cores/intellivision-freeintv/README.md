# Intellivision: FreeIntv, PurCore build of the usual core (PINTV)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[FreeIntv](https://github.com/libretro/FreeIntv) by David Richardson, at commit
`73d7dc863e0cadc798c0cdf110901dd0a0ed8c36`, unchanged.

**[Download](../../downloads/h700-intellivision-freeintv-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 13 % of one processor core. The usual core, not changed by us.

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
| [Intellivision](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/intellivision) | **42.6** seconds, full speed is 42.0 | up to 13 %<br>12 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `E4AA9735`.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart", and leaving and going on later all worked on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `freeintv_h700_libretro.so` to the folder of RetroArch's cores and `freeintv_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Intellivision (FreeIntv for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**This file needs glibc 2.33 or newer.** On an older system, build it yourself: the build below only needs 2.27.

The core needs `exec.bin` and `grom.bin` in the system folder. They aren't included. Our benchmark ran with small start programs of our own.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/freeintv_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of FreeIntv. Please don't report problems with it to them.
