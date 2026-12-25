# Nintendo 64: Mupen64Plus-Next for the H700

[Mupen64Plus-Next](https://github.com/libretro/mupen64plus-libretro-nx) by m4xw, gonetz, the Mupen64Plus team and contributors, at commit
`8623e490a8773fcb6c10f424cebbdb0ac44e88ea`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-n64-mupen64plus-next-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

[N64 Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/n64) on the handheld, the original with version 1 and this core with version 2. Both versions have the same scenes, so the numbers can be compared:

| Scene | Original core: speed, pictures a second (lowest) | This core |
|---|---|---|
| WORLD | 65 %, 19.5 (16) | 99 %, 29.7 (29) |
| CROWD | 66 %, 19.8 (19) | 99 %, 29.7 (29) |
| EFFECTS | 65 %, 19.5 (17) | 99 %, 29.7 (29) |
| SPLIT | 60 %, 17.8 (15) | 99 %, 29.7 (29) |
| **Score** (1000 is full speed) | **639** | **993** |

The console itself makes 30 pictures a second here. The check number was right both times (`2FB0369B`).

- **Part of that gain comes from our own changed player,** which leaves a picture out when the graphics chip is late. The player isn't in this pack. How fast the core is in RetroArch wasn't measured.
- A saved state could be written and loaded.
- **A newer version, [release 2](release-2/README.md), is the one we recommend now.** It has also run on the handheld, with version 3 of the benchmark, which is harder.
- The newest one, [release 3](release-3/README.md), needs fewer drawing orders, but it has only been tested on a PC.

The file in the download ran the whole benchmark (version 3) on a computer, as ARM code in a simulated processor (qemu), and had the right check number `EA819064` in its memory. The drawing was left out in that run.

The file that ran on the handheld was an earlier build from the same patch, which also wrote its speed into a log. The download is a fresh, clean build without that and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Graphics (GLideN64):** the depth values that go into the console's memory are written by another processor core. Copies between the graphics chip and that memory take a shorter way. A picture that didn't change isn't drawn again.
- **Sound:** the common steps of the sound programs are calculated faster.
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
