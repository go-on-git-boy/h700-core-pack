# Neo Geo Pocket and Neo Geo Pocket Color: RACE, PurCore build of the usual core (PNGP)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[RACE](https://github.com/libretro/RACE) by Judge_, Flavor, Akop Karapetyan and others, at commit
`c660d9ab5aafb47aefff90182ca90d319ad9b077`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The core has a copy of the console's memory in it, taken right after the original start program ran. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 27 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **87** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 15 |
| Battery, up to 15 | 12 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Neo Geo Pocket](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/neo-geo-pocket) | **42.5** seconds, full speed is 42.2 | up to 27 % |
| [Neo Geo Pocket Color](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/neo-geo-pocket-color) | **42.4** seconds, full speed is 42.2 | up to 27 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `3281BACB`.
- **The handheld ran a build by libretro of the same version.** On a computer both showed the same pictures and made the same sound.
- On a computer, as ARM code in a simulated processor (qemu), the file that comes with NextUI and a fresh build from the script here both ran the whole benchmarks with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip, nothing in the program itself.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No BIOS file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/race_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)).

This isn't a release by the makers of RACE. Please don't report problems with it to them.
