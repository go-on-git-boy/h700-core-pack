# PlayStation: PCSX ReARMed, PurCore build of the usual core (PPS)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PCSX ReARMed](https://github.com/libretro/pcsx_rearmed) by the PCSX team, notaz and Exophase, at commit
`e18c57469424764a191275868fa292da5899cb42`, unchanged.

**[Download](../../downloads/h700-ps1-pcsx-rearmed-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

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
| [PlayStation](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/ps1) | **42.6** seconds, full speed is 42.0 | up to 37 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `13165293`.
- **The handheld ran a build by libretro of the same version.** The file in the download is a later build by libretro of the same version (r26l-178-ge18c574). On a computer both showed the same pictures. The sound differs a little.
- On a computer, as ARM code in a simulated processor (qemu), the file in the download and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures were the same. The sound differs a little, probably because of another compiler.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- That was version 3 of the benchmark. The newer versions haven't run on the handheld yet.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `pcsx_rearmed_h700_libretro.so` to the folder of RetroArch's cores and `pcsx_rearmed_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "PlayStation (PCSX ReARMed for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**This file needs glibc 2.38 or newer.** On an older system, build it yourself: the build below only needs 2.27.

No BIOS file is needed, the core has its own replacement. With an original one (`scph5501.bin` and others) in the system folder more games work. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/pcsx_rearmed_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PCSX ReARMed. Please don't report problems with it to them.
