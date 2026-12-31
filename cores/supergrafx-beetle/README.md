# SuperGrafx: Beetle SuperGrafx, PurCore build of the usual core (PSGFX)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Beetle SuperGrafx](https://github.com/libretro/beetle-supergrafx-libretro) by the Mednafen team, at commit
`9c11dcd213a79d57d2c86313971631af801f2cdc`, unchanged.

**[Download](../../downloads/h700-supergrafx-beetle-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 24 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **88** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 15 |
| Battery, up to 15 | 13 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [SuperGrafx](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/supergrafx) | **42.1** seconds, full speed is 42.2 | up to 24 %<br>22 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `818BE556`.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), libretro's file and ours both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart", and leaving and going on later all worked on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `mednafen_supergrafx_h700_libretro.so` to the folder of RetroArch's cores and `mednafen_supergrafx_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "SuperGrafx (Beetle SuperGrafx for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed for cartridges. CD games need `syscard3.pce` in the system folder. It isn't included. **Set the core option "Force SuperGrafx Emulation" to on for SuperGrafx games,** else the picture of our benchmark stays black.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/mednafen_supergrafx_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Beetle SuperGrafx. Please don't report problems with it to them.
