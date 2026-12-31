# Macintosh: Mini vMac, PurCore build of the usual core (PMAC)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Mini vMac](https://github.com/libretro/libretro-minivmac) by Paul C. Pratt and others, at commit
`babdf7b53d361a7225858b68a8a64efe8b06f5e5`, unchanged.

**[Download](../../downloads/h700-macintosh-minivmac-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 33 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **80** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 11 |
| Speed, up to 25 | 24 |
| Stutter, up to 15 | 13 |
| Battery, up to 15 | 12 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Macintosh](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/macintosh) | **42.8** seconds, full speed is 42.0 | up to 33 %<br>29 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `DA3063FC`.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- It has no saved states. Nobody listened to the sound there.
- Known fault: no saved states.
- Known fault: "Restart" in NextUI's player does nothing.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `minivmac_h700_libretro.so` to the folder of RetroArch's cores and `minivmac_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Macintosh (Mini vMac for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**This file needs glibc 2.33 or newer.** On an older system, build it yourself: the build below only needs 2.27.

The core needs `MacII.ROM` in the system folder. It isn't included. Our benchmark ran with a small start program of our own.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/minivmac_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0 ([text](LICENSE)).

This isn't a release by the makers of Mini vMac. Please don't report problems with it to them.
