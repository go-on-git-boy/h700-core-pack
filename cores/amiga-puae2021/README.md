# Commodore Amiga, CD32 and CDTV: PUAE 2021, PurCore build of the usual core (PPUAE)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PUAE 2021](https://github.com/libretro/libretro-uae) by the UAE team, at commit
`7cb57adb4b83f7d00c02c34f84a400afd4d0613e`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The core has the files of WHDLoad in it, which may only be passed on as the unchanged original package. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 97 % speed with at most 97 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **71** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 24 |
| Stutter, up to 15 | 3 |
| Battery, up to 15 | 9 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Amiga](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/amiga) | **42.9** seconds, full speed is 42.0 | up to 49 % |
| [Amiga CD32](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/amiga-cd32) | **44.1** seconds, full speed is 44.0 | up to 97 %<br>78 % on average |
| [Amiga CDTV](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/amiga-cdtv) | **42.5** seconds, full speed is 42.0 | up to 44 %<br>42 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `18255209`, `695BDDA0`.
- **The handheld ran a build by libretro of the same version.** On a computer both showed the same pictures and made the same sound.
- On a computer, as ARM code in a simulated processor (qemu), the file that comes with NextUI and a fresh build from the script here both ran the whole Amiga benchmark with the right check number. All pictures were the same. The sound differs a little, probably because another compiler rounds differently. The fresh build also ran the CD32 and CDTV benchmarks with the right check numbers.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- CD32 and CDTV ran in a newer build of the same core by libretro, with the free start program AROS.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip, and two small changes in how text is copied.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

The core has a free replacement for the start program (AROS). Many games need an original one, such as `kick34005.A500`, in the system folder. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/puae2021_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0 ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PUAE 2021. Please don't report problems with it to them.
