# Commodore 64: VICE x64, PurCore build of the usual core (PC64)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[VICE x64](https://github.com/libretro/vice-libretro) by the VICE team, at commit
`cd72607de795d70fee50b77b8ada053c7847ef55`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The core has the start programs and letters of the computer in it, which belong to Commodore's successors. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 37 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **84** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 13 |
| Battery, up to 15 | 11 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Commodore 64](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/c64-c128) | **42.2** seconds, full speed is 42.0 | up to 37 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `07DABD46`.
- **The handheld ran a build by libretro of the same version.** On a computer the pictures that we compared were the same. This core starts a little differently every time.
- On a computer, as ARM code in a simulated processor (qemu), the file that comes with NextUI and a fresh build from the script here both ran the whole benchmark with the right check number. The pictures that we compared were the same. This core starts a little differently every time, so a complete comparison isn't possible.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip, nothing in the program itself.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No extra file is needed, they are in the core that you build.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/vice_x64_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of VICE x64. Please don't report problems with it to them.
