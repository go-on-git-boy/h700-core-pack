# Casio Loopy: Gloopy, PurCore build of the usual core (PLOOPY)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Gloopy](https://github.com/seriamaugenlicher/gloopy) by PSI, kasami and partlyhuman (LoopyMSE), and SMG, at commit
`0aa8da57698bde74b9ee2831e3824300f996dca4`, unchanged.

**[Download](../../downloads/h700-casio-loopy-gloopy-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 63 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **78** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 9 |
| Battery, up to 15 | 9 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Casio Loopy](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/casio-loopy) | **42.6** seconds, full speed is 42.2 | up to 63 %<br>60 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `406EAE18`.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), libretro's file and ours both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart", and leaving and going on later all worked on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `gloopy_h700_libretro.so` to the folder of RetroArch's cores and `gloopy_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Casio Loopy (Gloopy for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed, the core has its own free replacement. The originals are `loopy_bios.bin` and `loopy_soundbios.bin`. They aren't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/gloopy_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-3.0 ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Gloopy. Please don't report problems with it to them.
