# Galaksija: Galaksija, PurCore build of the usual core (PGALAKSIJA)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Galaksija](https://github.com/libretro/galaxy-libretro) by nikp123, at commit
`185758296c17f59cba832511139381a197986474`, unchanged.

**There is no finished core to download.** Its source names no license, and the core has the start programs of the computer in it. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 15 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **87** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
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
| [Galaksija](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/galaksija) | **41.9** seconds, full speed is 42.0 | up to 15 %<br>11 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `3F95`.
- **A finished file ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number (it has only four digits). All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested there, because the pause menu doesn't open. Nobody listened to the sound there.
- Known fault: the pause menu of NextUI's player doesn't open.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No extra file is needed, they are in the core that you build.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/galaksija_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

none given in its source ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Galaksija. Please don't report problems with it to them.
