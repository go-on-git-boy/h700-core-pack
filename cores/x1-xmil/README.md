# Sharp X1: X Millennium, PurCore build of the usual core (PX1)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[X Millennium](https://github.com/libretro/xmil-libretro) by Yui and the libretro team, at commit
`b04001664e6f2620e04bc5408b3decda4a185f54`, unchanged.

**[Download](../../downloads/h700-x1-xmil-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 96 % speed with at most 8 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **83** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
| Speed, up to 25 | 23 |
| Stutter, up to 15 | 13 |
| Battery, up to 15 | 14 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Sharp X1](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/x1) | **45.1** seconds, full speed is 43.6 | up to 8 %<br>7 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `F947DE63`.
- **The file in the download is a fresh build of the source below. Our own earlier build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), both files ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- "Continue" after leaving a game and "Restart" didn't work. Nobody listened to the sound there.
- Full speed for this benchmark is about 43.6 seconds from the first scene to the result page, counted in an emulator on a computer. This page said 42 before, and called the core too slow. That was wrong.
- Known fault: "Continue" after leaving a game and "Restart" don't work in NextUI's player.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `x1_h700_libretro.so` to the folder of RetroArch's cores and `x1_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Sharp X1 (X Millennium for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The core needs `IPLROM.X1` in the folder `xmil` of the system folder. It isn't included. Our benchmark ran without it.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/x1_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

BSD-3-Clause ([text](LICENSE)).

This isn't a release by the makers of X Millennium. Please don't report problems with it to them.
