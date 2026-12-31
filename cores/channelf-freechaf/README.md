# Channel F: FreeChaF, PurCore build of the usual core (PCHANF)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[FreeChaF](https://github.com/libretro/FreeChaF) by David Richardson, at commit
`76c7a84f1f7e80f3e6f2bba96fe100cb24e99124`, unchanged.

**[Download](../../downloads/h700-channelf-freechaf-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 7 % of one processor core. The usual core, not changed by us.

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
| [Channel F](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/channelf) | **42.2** seconds, full speed is 42.0 | up to 7 %<br>6 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `A0B105AA`.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart", and leaving and going on later all worked on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `freechaf_h700_libretro.so` to the folder of RetroArch's cores and `freechaf_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Channel F (FreeChaF for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**This file needs glibc 2.33 or newer.** On an older system, build it yourself: the build below only needs 2.27.

No BIOS file is needed for our benchmark, the core has its own replacement. The originals are `sl31253.bin` and `sl31254.bin`. They aren't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/freechaf_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-3.0 ([text](LICENSE)).

This isn't a release by the makers of FreeChaF. Please don't report problems with it to them.
