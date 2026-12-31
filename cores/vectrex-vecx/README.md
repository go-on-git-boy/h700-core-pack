# Vectrex: VecX, PurCore build of the usual core (PVEC)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[VecX](https://github.com/libretro/libretro-vecx) by Valavan Manohararajah, John Hawthorn and others, at commit
`51a5611a5ba45e1a1ab00fe91dc7cb098a970acd`, unchanged.

**There is no finished core to download.** The core has the start program of the console in it, which belongs to its makers. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Right result page, the time wasn't noted with at most 19 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **at least 48** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | – |
| Stutter, up to 15 | 0 |
| Battery, up to 15 | 13 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer. "At least": a part wasn't measured and got no points.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it ran our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Vectrex](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/vectrex) | not noted, right result page | up to 19 %<br>18 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- No check number was read, but the result page was right.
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

`./build.sh` gets the original source and the compiler, and builds `out/vecx_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-3.0 ([text](LICENSE)).

This isn't a release by the makers of VecX. Please don't report problems with it to them.
