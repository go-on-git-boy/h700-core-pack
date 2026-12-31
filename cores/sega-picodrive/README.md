# Genesis, Sega CD, 32X, Master System, Game Gear, SG-1000 and Sega Pico: PicoDrive, PurCore build of the usual core (PMD)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PicoDrive](https://github.com/irixxxx/picodrive) by fDave, notaz and irixxxx, at commit
`b0be121b7d58d6ee1ee2809974e62893c80a8264`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-sega-picodrive-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 47 % of one processor core. The usual core, not changed by us. **No commercial use.**

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **78** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 11 |
| Speed, up to 25 | 24 |
| Stutter, up to 15 | 11 |
| Battery, up to 15 | 12 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Genesis](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/genesis) | **42.4** seconds, full speed is 42.0 | up to 37 % |
| [Sega CD](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/sega-cd) | **42.9** seconds, full speed is 42.1 | up to 38 % |
| [32X](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/32x) | **42.5** seconds, full speed is 42.0 | up to 47 % |
| [Master System](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/sms) | **42.4** seconds, full speed is 42.2 | up to 14 % |
| [Game Gear](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/gg) | **42.6** seconds, full speed is 42.2 | up to 10 % |
| [SG-1000](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/sg1000) | **42.6** seconds, full speed is 42.2 | up to 13 % |
| [Sega Pico](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/sega-pico) | **42.2** seconds, full speed is 42.0 | up to 31 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `E5F27F51`, `7B750D5B`, `5881B724`, `83309A0F`, `1A3A76D6`, `0D5C1E98`, `83A7C35A`.
- **The file in the download ran on the handheld.** It is the one that comes with [NextUI v6.15.0-pvaibhav.7](https://github.com/pvaibhav/NextUI/releases/tag/v6.15.0-pvaibhav.7).
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmarks with the right check number. Pictures and sound were the same, except in one scene of the Genesis and the Sega Pico: **in the file that ran, a few small pieces are missing in a very crowded picture** (of the word CROWD only the D is there). The build from the script here shows them.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- The Genesis, Master System and Game Gear benchmarks were version 2. Version 3 of them is online now and hasn't run on the handheld yet.
- Known fault: enlarged, turned pictures on the Sega CD have small notches.
- Known fault: a few small pieces are missing in very crowded Genesis pictures.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip, nothing in the program itself.

## Install in RetroArch

1. Unpack the download.
2. Copy `picodrive_h700_libretro.so` to the folder of RetroArch's cores and `picodrive_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Genesis, Sega CD, 32X, Master System, Game Gear, SG-1000 and Sega Pico (PicoDrive for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed for cartridges. Sega CD games need `bios_CD_U.bin`, `bios_CD_E.bin` or `bios_CD_J.bin` in the system folder. They aren't included. Our Sega CD benchmark runs without.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/picodrive_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

**No commercial use.** The license of PicoDrive forbids selling it and using it in a commercial product or activity. So this core **may not be bundled with anything that is sold**. Text: [LICENSE](LICENSE).
The license also asks for the complete source beside a changed version. It is here: [h700-sega-picodrive-1-source.tar.xz](../../downloads/h700-sega-picodrive-1-source.tar.xz). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PicoDrive. Please don't report problems with it to them.
