# Elektronika BK-0010 and BK-0011M: bk, PurCore build of the usual core (PBK)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[bk](https://github.com/libretro/bk-emulator) by Eric A. Edwards, Leonid A. Broukhis and others, at commit
`92042a753289cedf05e7e6bd8e75849f83e48966`, unchanged.

**[Download](../../downloads/h700-bk0010-bk-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 12 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **87** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 15 |
| Battery, up to 15 | 14 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Elektronika BK-0010](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/bk0010) | **43.5** seconds, full speed is 43.5 | up to 12 %<br>8 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `2D20982F`.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- "Continue" after leaving a game didn't work. Nobody listened to the sound there.
- Known fault: "Continue" after leaving a game doesn't work in NextUI's player.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `bk_h700_libretro.so` to the folder of RetroArch's cores and `bk_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Elektronika BK-0010 and BK-0011M (bk for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The core needs the start programs of the computer, such as `MONIT10.ROM` and `BASIC10.ROM`, in the folder `bk` of the system folder. They aren't included. Our benchmark ran with small start programs of our own.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/bk_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

free to use, copy and change ([text](LICENSE)).

This isn't a release by the makers of bk. Please don't report problems with it to them.
