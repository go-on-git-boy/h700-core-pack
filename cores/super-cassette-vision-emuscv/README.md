# Super Cassette Vision: EmuSCV, PurCore build of the usual core (PSCV)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[EmuSCV](https://gitlab.com/MaaaX-EmuSCV/libretro-emuscv) by MaaaX and Toshiya Takeda, at commit
`33900ce24f45c429b533fdae7844e04d64a9a1b9`, unchanged.

**[Download](../../downloads/h700-super-cassette-vision-emuscv-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 16 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **at least 46** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
| Speed, up to 25 | – |
| Stutter, up to 15 | 0 |
| Battery, up to 15 | 13 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer. "At least": a part wasn't measured and got no points.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it ran our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Super Cassette Vision](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/super-cassette-vision) | full speed, seconds not noted | up to 16 %<br>16 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `8963B495`.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026. We only completed its list of needed system libraries, else it didn't start.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading and "Restart" worked on the handheld. Nobody listened to the sound there.
- Known fault: "Continue" in NextUI's player starts the game anew instead of at the saved spot. Loading from the menu works.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `emuscv_h700_libretro.so` to the folder of RetroArch's cores and `emuscv_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Super Cassette Vision (EmuSCV for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**This file needs glibc 2.33 or newer.** On an older system, build it yourself: the build below only needs 2.27.

Real games need `upd7801g.s01` in the system folder. It isn't included. Our benchmark ran with a small start program of our own and the core option that checks this file switched off.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/emuscv_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-3.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of EmuSCV. Please don't report problems with it to them.
