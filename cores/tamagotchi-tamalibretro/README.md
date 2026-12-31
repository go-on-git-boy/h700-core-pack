# Tamagotchi: TamaLIBretro, PurCore build of the usual core (PTAMA)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[TamaLIBretro](https://github.com/celerizer/TamaLIBretro) by Jean-Christophe Rona and Keith Bourdon, at commit
`ea8dd612eaab375a04f976149dc693cb5d208b27`, unchanged.

**[Download](../../downloads/h700-tamagotchi-tamalibretro-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Right result page, the time wasn't noted with at most 4 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **at least 50** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | – |
| Stutter, up to 15 | 0 |
| Battery, up to 15 | 15 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer. "At least": a part wasn't measured and got no points.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it ran our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Tamagotchi](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/tamagotchi) | not noted, right result page | up to 4 %<br>3 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `5ACDF68C`.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), libretro's file and ours both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart", and leaving and going on later all worked on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `tamalibretro_h700_libretro.so` to the folder of RetroArch's cores and `tamalibretro_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Tamagotchi (TamaLIBretro for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed. The program of a real Tamagotchi is needed as the game. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/tamalibretro_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0 ([text](LICENSE)).

This isn't a release by the makers of TamaLIBretro. Please don't report problems with it to them.
