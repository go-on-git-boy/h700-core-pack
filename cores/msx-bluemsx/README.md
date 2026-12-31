# MSX: blueMSX, PurCore build of the usual core (PMSX)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[blueMSX](https://github.com/libretro/blueMSX-libretro) by Daniel Vik and the blueMSX team, at commit
`75de53a3c851e1e951f09add6b59314cdf06b46b`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The core has recorded speech from two commercial cartridges in it. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 24 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **88** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 15 |
| Battery, up to 15 | 13 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [MSX](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/msx) | **42.9** seconds, full speed is 42.5 | up to 24 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `3C746828`.
- **The handheld ran a build by libretro of the same version.** On a computer both showed the same pictures and made the same sound.
- On a computer, as ARM code in a simulated processor (qemu), the file that comes with NextUI and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures were the same. The sound differs a little, probably because another compiler rounds differently.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip, nothing in the program itself.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

The core needs the folders `Machines` and `Databases` of blueMSX in the system folder. The free C-BIOS in them is enough for cartridges.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/bluemsx_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0 ([text](LICENSE)).

This isn't a release by the makers of blueMSX. Please don't report problems with it to them.
