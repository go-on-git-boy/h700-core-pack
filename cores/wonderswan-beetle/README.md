# WonderSwan and WonderSwan Color: Beetle WonderSwan, PurCore build of the usual core (PWS)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Beetle WonderSwan](https://github.com/libretro/beetle-wswan-libretro) by Dox and the Mednafen team, at commit
`4b01295838ea89e3f1355bbe4cb5cf98aa6108cd`, unchanged.

**[Download](../../downloads/h700-wonderswan-beetle-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 97 % speed with at most 42 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **81** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 24 |
| Stutter, up to 15 | 11 |
| Battery, up to 15 | 11 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [WonderSwan](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/wonderswan) | **42.1** seconds, full speed is 41.7 | up to 40 % |
| [WonderSwan Color](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/wonderswan-color) | **42.6** seconds, full speed is 41.7 | up to 42 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `FB8155DD`, `FE9711B3`.
- **The handheld ran a build by libretro of the same version.** The file in the download is built by us from the source below. On a computer both showed the same pictures and made the same sound.
- On a computer, as ARM code in a simulated processor (qemu), this file ran both whole benchmarks with the right check number.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `mednafen_wswan_h700_libretro.so` to the folder of RetroArch's cores and `mednafen_wswan_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "WonderSwan and WonderSwan Color (Beetle WonderSwan for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/mednafen_wswan_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)).

This isn't a release by the makers of Beetle WonderSwan. Please don't report problems with it to them.
