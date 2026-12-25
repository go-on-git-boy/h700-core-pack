# Nintendo 64: Mupen64Plus-Next for the H700

[Mupen64Plus-Next](https://github.com/libretro/mupen64plus-libretro-nx) by m4xw, gonetz, the Mupen64Plus team and contributors, at commit
`8623e490a8773fcb6c10f424cebbdb0ac44e88ea`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-n64-mupen64plus-next-3.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

Everything here is for the [N64 Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/n64). Its version 3 is much harder than versions 1 and 2, so compare only numbers of the same version.

### This version, on an RG35XX SP

**Score 929 of 1000** in version 3 of the benchmark, and 918 in a second run, in which the load was measured too. The check number was right (`EA819064`).

| Scene | Speed | Version before |
|---|---|---|
| WORLD | 97 % | 88 % |
| CROWD | 99 % | 95 % |
| EFFECTS | 94 % | 84 % |
| SPLIT | **82 %** | 68 % |

- **SPLIT is still too heavy.** The busiest part took up to 99 % of one processor core.
- Saving and loading a state worked.
- **Some figures look stretched into flat sheets** on the handheld. The version before does the same. We don't know the cause yet.
- The sound output was running, but nobody has listened to it yet.

### This version, on a computer

It is made for the scene SPLIT, which was far too heavy in the version before. N64 games send their triangles in many small portions, and the graphics driver needs time for every one. Drawing orders for half a picture in version 3 of the benchmark:

| Scene | Version before | This version |
|---|---|---|
| WORLD | 394 | **48** |
| CROWD | 468 | **63** |
| EFFECTS | 626 | **98** |
| SPLIT | 772 | **94** |

By calculation, load of the busiest part as a share of one processor core at 1512 MHz.
**These numbers are calculated, not measured,** and the graphics chip isn't counted. The calculation uses another graphics driver than the handheld's. The handheld's needs more time for each order.

| Scene | Version before | This version |
|---|---|---|
| WORLD | 59 % | **55 %** |
| CROWD | 57 % | **54 %** |
| EFFECTS | 63 % | **58 %** |
| SPLIT | 97 % | **88 %** |

- The whole benchmark gave the same 1,233 pictures with this version and the one before. Only the result page differs, because it shows measured times.
- No real games were tried, and neither was the option "Threaded Renderer".

### Versions before, on an RG35XX SP

The version before scored **830 of 1000**, and 808 in another run, in version 3 of the benchmark, with the right check number (`EA819064`):

| Scene | Speed | Pictures a second (lowest) |
|---|---|---|
| WORLD | 88 % | 26.4 (22) |
| CROWD | 95 % | 28.4 (26) |
| EFFECTS | 84 % | 25.1 (24) |
| SPLIT | **68 %** | 20.2 (17) |

The first version was compared with the original core. Versions 1 and 2 of the benchmark have the same scenes:

| Scene | Original core: speed, pictures a second (lowest), benchmark version 1 | Our first version, benchmark version 2 |
|---|---|---|
| WORLD | 65 %, 19.5 (16) | 99 %, 29.7 (29) |
| CROWD | 66 %, 19.8 (19) | 99 %, 29.7 (29) |
| EFFECTS | 65 %, 19.5 (17) | 99 %, 29.7 (29) |
| SPLIT | 60 %, 17.8 (15) | 99 %, 29.7 (29) |
| **Score** (1000 is full speed) | **639** | **993** |

- The console itself makes 30 pictures a second in these scenes.
- **Part of the speed comes from our own changed player,** which leaves a picture out when the graphics chip is late. The player isn't in this pack. How fast the core is in RetroArch wasn't measured.
- With the first version, a saved state could be written and loaded.
- The original core wasn't measured with version 3.

The file in the download ran the whole benchmark (version 3) on a computer, as ARM code in a simulated processor (qemu), and had the right check number `EA819064` in its memory. The drawing was left out in that run.

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Drawing:** triangles that follow each other without a change of settings are sent together, in one drawing order. Each point also takes less memory on its way to the graphics driver, 52 bytes instead of 88.
- **Processor:** the check whether a game has changed its own program compares 64 bytes at a time. That is about ten times faster.
- **Graphics (GLideN64):** the depth values that go into the console's memory are written by another processor core. Copies between the graphics chip and that memory take a shorter way. A picture that didn't change isn't drawn again.
- **Sound:** the common steps of the sound programs are calculated faster.
- **Repair:** the core switches between two programs of its own. It keeps the processor's registers d8 to d15 when it does, as the rules for this processor want.
- **Saved states:** the core waits until the console exists before it loads one, for programs that go on with a game where it was left.

## Install in RetroArch

1. Unpack the download.
2. Copy `mupen64plus_next_h700_libretro.so` to the folder of RetroArch's cores and `mupen64plus_next_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Nintendo 64 (Mupen64Plus-Next for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It needs a program that offers OpenGL ES 3 to cores. A BIOS isn't needed.

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/mupen64plus_next_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Mupen64Plus-Next. Please don't report problems with it to them.
