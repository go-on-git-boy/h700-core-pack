# DOS: DOSBox Pure, PurCore build of the usual core (PDOS)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[DOSBox Pure](https://github.com/libretro/dosbox-pure) by Psyraven (Bernhard Schelling) and the DOSBox team, at commit
`e39497e7c2a32c67c26e6598dd14f6d58c384bfd`, unchanged.

**[Download](../../downloads/h700-dos-dosbox-pure-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** **Too slow:** 84 % speed with at most 29 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **56** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
| Speed, up to 25 | 10 |
| Stutter, up to 15 | 0 |
| Battery, up to 15 | 13 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it ran our benchmark on the handheld, **though too slowly**. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [DOS](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/dos) | **49.9** seconds, full speed is 42.0 | up to 29 %<br>24 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `E9DEFE70`.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), libretro's file and ours both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- "Continue" after leaving a game didn't work ("Invalid file format"). Nobody listened to the sound there.
- **It ran too slowly, but the processor isn't the reason.** DOS shows 70 pictures a second. NextUI's player shows at most one picture of the core per picture of the screen, so about 60 a second. In other players that may differ, we haven't tried it.
- Known fault: "Continue" after leaving a game doesn't work in NextUI's player.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `dosbox_pure_h700_libretro.so` to the folder of RetroArch's cores and `dosbox_pure_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "DOS (DOSBox Pure for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No extra file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/dosbox_pure_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)).

This isn't a release by the makers of DOSBox Pure. Please don't report problems with it to them.
