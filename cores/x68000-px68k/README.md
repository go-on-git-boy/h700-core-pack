# Sharp X68000: PX68k, PurCore build of the usual core (PX68000)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PX68k](https://github.com/libretro/px68k-libretro) by hissorii, kenjo and others, at commit
`d61c37ba7d744137642d0f871fd2296ac3337527`, unchanged.

**There is no finished core to download.** Its parts have licenses that don't fit together. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 6 % too fast in NextUI's player with at most 29 % of one processor core. The usual core, not changed by us. **No commercial use.**

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **85** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 14 |
| Battery, up to 15 | 13 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it ran our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Sharp X68000](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/x68000) | **39.5** seconds, full speed is 42.0 | up to 29 %<br>21 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `1EE6DE69`.
- **A finished file ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- The handheld test noted no fault with saving, loading, "Restart" or leaving and going on later. A saved state is 15.5 MB. Nobody listened to the sound there.
- Known fault: our benchmark ran 6 % too fast in NextUI's player. The core says 60 pictures a second, the computer shows about 55.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

The core needs `iplrom.dat` and `cgrom.dat` in the folder `keropi` of the system folder. They aren't included. Our benchmark ran with a small start program of our own.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/px68k_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

**No commercial use.** Parts of it (the original WinX68k code and fmgen by cisc) allow no commercial use. So this core **may not be bundled with anything that is sold**. Text: [LICENSE](LICENSE). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PX68k. Please don't report problems with it to them.
