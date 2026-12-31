# ScummVM adventure games: ScummVM, PurCore build of the usual core (PSCUMMVM)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[ScummVM](https://github.com/libretro/scummvm) by the ScummVM team, at commit
`9ca99835452ed8a1c2ef22d6e30a4795e5417877`, unchanged.

**[Download](../../downloads/h700-scummvm-scummvm-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with 30 % of one processor core on average. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **at least 72** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | – |
| Battery, up to 15 | 12 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer. "At least": a part wasn't measured and got no points.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [ScummVM](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/scummvm) | **42.3** seconds, full speed is 42.0 | up to 50 %<br>30 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `16116`.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), the file from the source here ran the whole benchmark to its result page with the right check number. Its pictures weren't compared one by one with libretro's, because this emulator draws by the clock, so two runs never give the same pictures.
- Saving, loading, "Restart" and leaving and going on later weren't tried on the handheld. Nobody listened to the sound there.
- "Up to" is a share of the clock speed at that moment, so at full clock it is less. The average is worked out for 1512 MHz.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `scummvm_h700_libretro.so` to the folder of RetroArch's cores and `scummvm_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "ScummVM adventure games (ScummVM for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No extra file is needed for our benchmark. Some games need the data files of ScummVM in the folder `scummvm` of the system folder. RetroArch offers them as "ScummVM.zip" under its core system files.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/scummvm_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-3.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of ScummVM. Please don't report problems with it to them.
