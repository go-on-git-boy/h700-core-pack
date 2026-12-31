# Arcadia 2001: AmiArcadia, PurCore build of the usual core (PARCADIA)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[AmiArcadia](https://github.com/warmenhoven/amiarcadia) by James Jacobs (Amigan Software) and Eric Warmenhoven, at commit
`8ca27c925833fe0021475155512c7f467924f647`, unchanged.

**There is no finished core to download.** The core has start programs of several old computers and consoles in it, which belong to others. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 31 % of one processor core. The usual core, not changed by us. **No commercial use.**

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **86** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 14 |
| Battery, up to 15 | 12 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Arcadia 2001](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/arcadia2001) | **41.4** seconds, full speed is 42.0 | up to 31 %<br>30 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `3A43F5D2`.
- **A finished file ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart", and leaving and going on later all worked on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No extra file is needed, it is in the core that you build.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/amiarcadia_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

**No commercial use.** Its author allows only noncommercial use. So this core **may not be bundled with anything that is sold**. Text: [LICENSE](LICENSE).

This isn't a release by the makers of AmiArcadia. Please don't report problems with it to them.
