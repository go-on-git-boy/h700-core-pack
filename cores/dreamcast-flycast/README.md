# Dreamcast: Flycast, PurCore build (PDC)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Flycast](https://github.com/flyinghead/flycast) by flyinghead and contributors, at commit
`6c97987589022eb883dcdc02c02ed69f1c44d247` (21 December 2026), plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-dreamcast-flycast-3.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP.** The download is release 3. It ran a game there; our benchmark and the score below are from release 2.

<!-- score -->
**In short:** Release 3 makes heavy scenes smoother: a heavy spot of Mat Hoffman's Pro BMX went to 29.8 new pictures a second on the handheld (25.6 before the last change). Release 2 scored 993 of 1000 in version 3 of our benchmark (the original core 806).

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 34ᴴ | **58** | **58°** |
| Runs, up to 10 | 7 | 7 | 7 |
| Faults, up to 15 | 15 | 15 | 15 |
| Speed, up to 25 | 0 | 24 | 24 |
| Stutter, up to 15 | 0 | 1 | 3 |
| Battery, up to 15 | 2 | 2 | 0 |
| Accuracy, up to 20 | 10 | 9 | 9 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. °: measured with the version before. ᴴ: the original was only measured on the handheld.

Still to gain: Processor use: one and a half cores. Slowest scene 96 %. Same picture as the original not proven. [How the points are given](../../SCORES.md).
<!-- /score -->

## Release 3 (2026-12-29)

New since release 2, for heavy scenes such as Mat Hoffman's Pro BMX:

- **Split Pictures** (option `reicast_split_pictures`, on from the start): the next picture is sorted on another processor core while the one before is drawn. It adds one picture of delay. With an earlier build of it, heavy scenes of our benchmark went from 36 to 43-44 pictures a second on the handheld.
- **Four sets of drawing buffers** are used in turn, so the graphics driver no longer copies them while the chip still reads them.

**On an RG35XX SP:** at a paused heavy spot of Mat Hoffman's Pro BMX this file showed **29.8 new pictures a second**, the build before the buffer change 25.6. That is still below full speed. Riding through the level and our benchmark haven't been measured with this file.

On a computer: saving, loading and quitting worked, and the pictures with Split Pictures were the same as without it.

## Results on an RG35XX SP (release 2)

[Dreamcast Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/dreamcast), version 2, which is much harder than version 1: **score 989 of 1000**, and 988 in a second
run. The check number was right (`AD7C3860`).

| Scene | Speed | Pictures a second (lowest) |
|---|---|---|
| STAGE | 97 % | 29.2 (24) |
| FIGHT | 100 % | 30.0 (30) |
| TEAM | 99 % | 29.7 (28) |
| SUPER | 99 % | 29.5 (28) |

- In version 3 of the benchmark, the newest, heavier and wanting 60 pictures a second, it scored **993 of 1000** on 2026-12-28 (the original core 806), with the right check number.
- In a later run on battery it scored 982, and took up to 88 % of one processor core.
- **The original Flycast scored 738 there,** in our own player and with our settings: 66, 68, 84 and 78 % speed, with 19.8 to 25.2 pictures a second.
- The sound output was running, but nobody has listened to it yet.

The file in the download (release 3) is the one that ran on the handheld on 2026-12-29. Building the same source again gives a file that differs in a few bytes of parts we didn't change, so a build of your own won't match it byte for byte.

### Arcade: Naomi and Atomiswave

This core also runs these two arcade boards. Both ran the first version of their benchmarks (the Dreamcast one on a cartridge, 30 pictures a second) at **full speed**, with the right check number (`AD7C3860`):

| Benchmark | Time | Load of the busiest processor core |
|---|---|---|
| [Naomi](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/arcade/naomi) | 43.6 seconds instead of 42.8 | 82 %, at most 87 % |
| [Atomiswave](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/arcade/atomiswave) | 43.4 seconds instead of 42.8 | 81 %, at most 86 % |

- Saving, loading, "Restart" and going on later worked on the Naomi. A saved state has 60 MB, and saving takes more than 20 seconds.
- They ran with a small start file of our own. Real games need `naomi.zip` or `awbios.zip`, which aren't included.
- **Naomi 2 is far too slow:** the first scene alone took 86 seconds.
- Version 3 of these benchmarks is out and hasn't run on the handheld yet.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

### Games, with the version before

No bought game was measured with this version yet. The numbers here are from the version before and its test builds.

| Game | First test builds | Later test build | Version before, as seen by its player |
|---|---|---|---|
| Tony Hawk's Pro Skater 2 | 35-39 % speed, 5-6 pictures a second | 99 % speed, 30 pictures a second | No slowdown seen |
| Marvel vs. Capcom 2 | 99 % speed, about 39 pictures a second | 98 % speed, 51 pictures a second | No slowdown seen |

| Benchmark or game | Result of the version before |
|---|---|
| [Dreamcast Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/dreamcast), version 1, which is much easier | Score **993** of 1000. All four scenes at 99 % speed, 59.5 pictures a second (lowest 56). |
| Mat Hoffman's Pro BMX | **Slowed down:** 21 to 28 pictures a second while riding, and 13 at 81 % speed in the heaviest spot |

The numbers in the first table were measured on the handheld, on different days and in different scenes. The first test builds already had some of
the changes, and the original Flycast wasn't measured with these games. The last column is what the handheld's owner saw while playing. All of this was on our own system with the open graphics driver (Mesa Panfrost).

## Results on a computer

Measured on a computer that was slowed down to about the speed of the handheld. Runs differ by 1 to 2 pictures a second.

| Test | Version before | This version |
|---|---|---|
| 100 pictures that change all the time, as in Marvel vs. Capcom 2 | 61 % speed, 20 pictures a second | 67 %, 24 |
| The same, slowed down less | 76 %, 24 | 93 %, 30 |
| A scene of thousands of small pieces, as in Mat Hoffman's Pro BMX | 52 %, 9 | 70 %, 19 |
| First scene of the [Dreamcast Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/dreamcast), version 2 | 57 %, 4.4 | 69 %, 9.9 |
| Fight Test | 93 %, 29 | 95 %, 32 |

The whole Dreamcast Benchmark, version 2, ran right on a computer with release 2 (check number `AD7C3860`). That file also ran it from start to
end as ARM code in a simulated processor (qemu), without the drawing, and had the same number in its memory.

## Install in RetroArch (Knulli, muOS, ROCKNIX and others)

1. Download [h700-dreamcast-flycast-3.zip](../../downloads/h700-dreamcast-flycast-3.zip) ("Download raw file" on that page) and
   unpack it.
2. Copy `flycast_h700_libretro.so` to the folder of your firmware's RetroArch cores, and `flycast_h700_libretro.info` to its
   core info folder. The firmware's own Flycast stays as it is.
   - Knulli: `/usr/lib/libretro/` and `/usr/share/libretro/info/`, then run `knulli-save-overlay`, or a restart undoes it.
   - Other firmwares: RetroArch shows both folders under Settings > Directory.
3. In RetroArch, choose Load Core, then "Dreamcast (Flycast for H700)", then your game.
4. Set the core options as in `recommended-options.opt`.

These steps haven't been tried on a handheld yet. Make a backup of your saves first: this core may use the same
save folder in RetroArch as the firmware's Flycast.

A BIOS isn't needed. If a game doesn't start without one, put your own `dc_boot.bin` into the folder `dc` of RetroArch's
system folder.

## What was changed

- **Graphics:** depth comes from the corners of the triangles where the driver allows it, not from every pixel, so the chip can
  skip hidden pixels. Rendered textures are copied without the driver's slow path, which is what held up Tony Hawk 2.
- **Heavy scenes:** small pieces that look alike are drawn together, also see-through ones where the order allows it. Two more
  processor cores do the sorting.
- **The emulated console goes on** as soon as its picture data has been read. It no longer waits for the sorting.
- **Pictures that change all the time** are compared before use. One that was only written again with the same content isn't
  loaded again.
- **Processor:** shorter translated code for 64-bit ARM, reordered for the Cortex-A53. While a game only waits, time passes at
  once and costs nothing.
- **Sound:** silent channels are skipped, and common cases take a shorter way. The samples stay the same.
- **Keep Full Speed** (core option, on by default): when a scene is too much, the emulated processor gets slower. The game then
  draws fewer pictures, but its speed and sound stay right.
- **Left-out pictures** (Auto Skip Frame): only if the graphics are what is late, and never while the emulated console doesn't have
  to wait for the drawing.
- Other defaults for some options, and the choice "Vblank Pacing" is gone because it is always on.

## Fight Test

![Two pictures of the Fight Test](benchmark/fight-test.png)

A self-made Dreamcast program for measuring speed. It loads the console like a 3D stage with 2D fighters, in four parts of ten
seconds each, and shows the pictures a second of each part in a table. All pictures and sounds are made by the program,
and the letters are a free font ([license](benchmark/FONT-LICENSE.txt)). It is
[here](../../downloads/fight-test-disc.zip) as a disc for any Dreamcast emulator. Source: [benchmark/](benchmark/), built with `benchmark/build.sh`.
The Fight Test is free for any noncommercial use and not for sale: [PolyForm Noncommercial 1.0.0](benchmark/LICENSE).
[Bundling](benchmark/BUNDLING.md) it with consoles and games is allowed.

On a desktop computer slowed down to about the speed of the handheld, skipping the waiting raised FIGHT from 40 to 58, TEAM from
29 to 43 and SUPER from 30 to 40 pictures a second.

## Build and license

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/flycast_libretro.so`.
What it needs is on the [main page](../../README.md#build).

License of the core and of our changes to it: GPL-2.0-or-later ([text](LICENSE)). The libraries in it: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).
