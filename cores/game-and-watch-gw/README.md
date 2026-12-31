# Game & Watch: gw-libretro, PurCore build of the usual core (PGW)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[gw-libretro](https://github.com/libretro/gw-libretro) by Andre Leiradella, at commit
`864cffd1a73acfecc79c9e9daec9f45d71b44efd`, unchanged.

**[Download](../../downloads/h700-game-and-watch-gw-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 52 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **80** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 11 |
| Battery, up to 15 | 11 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Game & Watch](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/game-and-watch) | **42.2** seconds, full speed is 42.0 | up to 52 %<br>36 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `7DD9A47B`.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), libretro's file and ours both ran the whole benchmark with the right check number. The sound and all pictures were the same, except for the time on the result page, which comes from the computer's clock.
- Loading a saved state and "Restart" didn't work. Nobody listened to the sound there.
- Known fault: loading a saved state and "Restart" don't work with our benchmark.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `gw_h700_libretro.so` to the folder of RetroArch's cores and `gw_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Game & Watch (gw-libretro for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed. The games are self-made copies in the format `.mgw`.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/gw_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

zlib license ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of gw-libretro. Please don't report problems with it to them.
