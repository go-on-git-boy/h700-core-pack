# Nintendo (NES): FCEUmm, the usual core

[All cores](../../README.md) · [Results](../../RESULTS.md)

[FCEUmm](https://github.com/libretro/libretro-fceumm) by the FCE Ultra team and CaH4e3, at commit
`fb919fb6fa881aaa6279b765d480220579e5c606`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-nes-fceumm-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 22 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **86** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 24 |
| Stutter, up to 15 | 14 |
| Battery, up to 15 | 13 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [NES](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/nes) | **42.6** seconds, full speed is 41.9 | up to 22 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `7AABB96A`.
- **The handheld ran a build by libretro of the same version.** The file in the download is the one that comes with [NextUI v6.15.0-pvaibhav.7](https://github.com/pvaibhav/NextUI/releases/tag/v6.15.0-pvaibhav.7). On a computer both made the same sound and the same pictures, except that the colors differ a tiny bit, because libretro's build has finer color steps.
- On a computer, as ARM code in a simulated processor (qemu), the file in the download and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- That was version 2 of the benchmark. Version 3 hasn't run on the handheld yet. On a computer it ran in the same emulator with the right check number.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip, nothing in the program itself.

## Install in RetroArch

1. Unpack the download.
2. Copy `fceumm_h700_libretro.so` to the folder of RetroArch's cores and `fceumm_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Nintendo (NES) (FCEUmm for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed for cartridges. The Famicom Disk System needs `disksys.rom` in the system folder. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/fceumm_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of FCEUmm. Please don't report problems with it to them.
