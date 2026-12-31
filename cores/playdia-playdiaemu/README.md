# Playdia: PlaydiaEmu, PurCore build of the usual core (PPLAYDIA)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PlaydiaEmu](https://github.com/AloysHF/PlaydiaEmu) by Aloys, at commit
`17d3b09522533651bb0b812ce05065b639083914`, unchanged.

**[Download](../../downloads/h700-playdia-playdiaemu-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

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
| [Playdia](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/playdia) | about **42.0** seconds, full speed is 42.0 | up to 12 %<br>11 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The disc can't show a check number. Its result page came at the right time.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark to its result page. All pictures and the sound were exactly the same, so this is the right source.
- It has no saved states. Nobody listened to the sound there.
- NextUI's player first ran it twice too fast. With "Core Sync" on Native, so at the console's own 30 pictures a second, it is right.
- Known fault: no saved states.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `playdiaemu_h700_libretro.so` to the folder of RetroArch's cores and `playdiaemu_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Playdia (PlaydiaEmu for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/playdiaemu_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

BSD-3-Clause ([text](LICENSE)).

This isn't a release by the makers of PlaydiaEmu. Please don't report problems with it to them.
