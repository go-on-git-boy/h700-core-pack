# Atari Lynx: Handy, PurCore build of the usual core (PLYNX)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Handy](https://github.com/libretro/libretro-handy) by Keith Wilkins and the libretro team, at commit
`bc55d462f0b2d6b073ea93dc552ebd73cec60fd1`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-atari-lynx-handy-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 26 % of one processor core. The usual core, not changed by us.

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
| [Atari Lynx](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/atari-lynx) | **42.4** seconds, full speed is 42.2 | up to 26 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `D3F34840`.
- **The handheld ran a build by libretro of the same version.** The file in the download is the one that comes with [NextUI v6.15.0-pvaibhav.7](https://github.com/pvaibhav/NextUI/releases/tag/v6.15.0-pvaibhav.7). On a computer both showed the same pictures and made the same sound.
- On a computer, as ARM code in a simulated processor (qemu), the file in the download and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip, nothing in the program itself.

## Install in RetroArch

1. Unpack the download.
2. Copy `handy_h700_libretro.so` to the folder of RetroArch's cores and `handy_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Atari Lynx (Handy for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed. The core can use `lynxboot.img` if it is in the system folder. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/handy_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

zlib license ([text](LICENSE)).

This isn't a release by the makers of Handy. Please don't report problems with it to them.
