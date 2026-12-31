# TurboGrafx-16 and TurboGrafx-CD: Beetle PCE Fast, PurCore build of the usual core (PPCE)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Beetle PCE Fast](https://github.com/libretro/beetle-pce-fast-libretro) by the Mednafen team, at commit
`2e08e70fdb558ad865b738d48ffab5b03c4716e7`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-turbografx-16-beetle-pce-fast-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 41 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **84** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 12 |
| Battery, up to 15 | 12 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [TurboGrafx-16](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/turbografx-16) | **42.2** seconds, full speed is 42.2 | up to 26 % |
| [TurboGrafx-CD](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/turbografx-cd) | **42.7** seconds, full speed is 42.2 | up to 41 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `A817A8F2`, `C20ECEA6`.
- **The handheld ran a build by libretro of the same version.** The file in the download is the one that comes with [NextUI v6.15.0-pvaibhav.7](https://github.com/pvaibhav/NextUI/releases/tag/v6.15.0-pvaibhav.7). On a computer both showed the same pictures and made the same sound.
- On a computer, as ARM code in a simulated processor (qemu), the file in the download and a fresh build from the script here both ran the whole benchmarks with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip, nothing in the program itself.

## Install in RetroArch

1. Unpack the download.
2. Copy `mednafen_pce_fast_h700_libretro.so` to the folder of RetroArch's cores and `mednafen_pce_fast_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "TurboGrafx-16 and TurboGrafx-CD (Beetle PCE Fast for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed for cartridges. CD games need `syscard3.pce` in the system folder. It isn't included. Our CD benchmark brings its own free start file; set the core option "CD BIOS" to "Games Express" for it.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/mednafen_pce_fast_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Beetle PCE Fast. Please don't report problems with it to them.
