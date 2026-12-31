# Game Boy and Game Boy Color: Gambatte, PurCore build of the usual core (PGB)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Gambatte](https://github.com/libretro/gambatte-libretro) by Sindre Aamås and the libretro team, at commit
`c0d68b5558324305da54bd5d1a31af66c4b0bf5a`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-gb-gambatte-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 29 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **87** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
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
| [Game Boy](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/gb) | **42.5** seconds, full speed is 42.2 | up to 19 % |
| [Game Boy Color](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/gbc) | **42.6** seconds, full speed is 42.2 | up to 29 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `25293BC3`, `40C40C48`.
- **The file in the download ran on the handheld.** It is the one that comes with [NextUI v6.15.0-pvaibhav.7](https://github.com/pvaibhav/NextUI/releases/tag/v6.15.0-pvaibhav.7).
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmarks with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- Those were version 2 of the Game Boy benchmark and version 1 of the Game Boy Color one. Versions 3 and 2 are online now and haven't run on the handheld yet.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip. NextUI added one thing: the core writes the colour of the screen grid to a small file for NextUI's own Game Boy look. In other players that does nothing..

## Install in RetroArch

1. Unpack the download.
2. Copy `gambatte_h700_libretro.so` to the folder of RetroArch's cores and `gambatte_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Game Boy and Game Boy Color (Gambatte for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/gambatte_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0 ([text](LICENSE)).

This isn't a release by the makers of Gambatte. Please don't report problems with it to them.
