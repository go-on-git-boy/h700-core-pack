# Flashback: REminiscence, PurCore build of the usual core (PFLASHBACK)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[REminiscence](https://github.com/libretro/REminiscence) by Gregory Montoir and Stuart Carnie, at commit
`e6c0b0039258004f8bc377ddb88c0e931db131ce`, unchanged.

**There is no finished core to download.** Its source names no license. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with 6 % of one processor core on average. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **at least 74** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | – |
| Battery, up to 15 | 14 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer. "At least": a part wasn't measured and got no points.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Flashback engine](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/flashback) | about **42.0** seconds, full speed is 42.0 | up to 19 %<br>6 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- No check number was read, but the result page was right.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), libretro's file and ours both ran the whole benchmark to the right result page. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart" and leaving and going on later weren't tried on the handheld. Nobody listened to the sound there.
- **In NextUI's player set "Core Sync" to Native.** The game runs at 50 pictures a second. "Up to" is a share of the clock speed at that moment, so at full clock it is less. The average is worked out for 1512 MHz.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

The core opens the data files of the game Flashback. No game is included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/reminiscence_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

none given in its source ([text](LICENSE)).

This isn't a release by the makers of REminiscence. Please don't report problems with it to them.
