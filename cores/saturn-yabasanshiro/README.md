# Sega Saturn: YabaSanshiro for the H700

[All cores](../../README.md) · [Results](../../RESULTS.md)

[YabaSanshiro](https://github.com/libretro/yabause) by devmiyax, the Yabause team and the libretro team, at commit
`848ad362e946dee15ff6f9fa66a61366913eda8e`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-saturn-yabasanshiro-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** **Still too slow:** 67 % speed in our benchmark, our first faster version had 57 %. "Continue" repaired.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | – | **–** | **40** |
| Runs, up to 10 | – | – | 7 |
| Faults, up to 15 | – | – | 15 |
| Speed, up to 25 | – | – | 0 |
| Stutter, up to 15 | – | – | 0 |
| Battery, up to 15 | – | – | 8 |
| Accuracy, up to 20 | – | – | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. The original has no fair number yet. This version has no number from a computer.

Still to gain: Speed: a third is missing. No other game tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**It is still too slow: 67 % speed.** In the [Saturn Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/saturn), version 1, the handheld took **62.9 seconds instead of 42.0**. So a game that loads the console as much as our benchmark runs in slow motion.

The newest Saturn Benchmark, version 2, is a different and heavier one. Timed from the progress bar on 2026-12-27 (performance mode on, check number not read), this core took **about 126 seconds** and the stock core **about 150**, where full speed is 42.

- The check number was right (`43A7C386`).
- Our first faster version took 73 seconds. The original core wasn't measured on the handheld.
- The busiest part took 74 % of one processor core on average and at most 82 %. Much of the time goes into sending small pictures to the graphics chip.
- Saving, loading, "Restart", and leaving and going on later all worked. A saved state has 9 MB.
- Nobody has listened to the sound yet.
- The whole benchmark ran right on a computer too, as ARM code. Pictures at two places were the same as before the last change, and four pictures of a run with our first changes were the same as from the original.
- **No bought game and no real BIOS was tried.**

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build of them. Its program code is the same, only the addresses in it are moved by 16 bytes.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Sound:** the sound part asked all the time how far the console is, which kept a whole processor core busy. Now it sleeps and is woken every 4 samples. The part for the turned background sleeps too.
- **Translated code:** a small map says first whether a changed place in memory holds any code. The next block of code is found faster.
- **Backgrounds:** the settings of scaled ones are looked at once a row, not at every point.
- **Small pictures** for the graphics chip are put together in ordinary memory and sent from there.
- **Fault fixed:** "Continue" in NextUI's player now goes on at the saved spot. Before, the game started anew.

## Install in RetroArch

1. Unpack the download.
2. Copy `yabasanshiro_h700_libretro.so` to the folder of RetroArch's cores and `yabasanshiro_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Sega Saturn (YabaSanshiro for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**It needs a player that gives it OpenGL ES 3,** such as RetroArch with the driver "gl" or "glcore". NextUI's own player can't do that. No BIOS is needed for our benchmark. Real games may want `saturn_bios.bin` in the system folder, it isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/yabasanshiro_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of YabaSanshiro. Please don't report problems with it to them.
