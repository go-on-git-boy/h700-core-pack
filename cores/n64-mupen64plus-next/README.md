# Nintendo 64: Mupen64Plus-Next for the H700

[Mupen64Plus-Next](https://github.com/libretro/mupen64plus-libretro-nx) by m4xw, gonetz, the Mupen64Plus team and contributors, at commit
`8623e490a8773fcb6c10f424cebbdb0ac44e88ea`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-n64-mupen64plus-next-4.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

Everything here is for the [N64 Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/n64). Its version 3 is much harder than versions 1 and 2, so compare only numbers of the same version.

### On an RG35XX SP

This version scores **977 of 1000** in version 3 of the benchmark, and 976 in a second run. The version before had 929, the one before that 830. The check number was right each time (`EA819064`).

| Scene | This version | Version before | The one before that |
|---|---|---|---|
| WORLD | **99 % speed** | 97 % | 88 % |
| CROWD | **99 %** | 99 % | 95 % |
| EFFECTS | **94 %** | 94 % | 84 % |
| SPLIT | **98 %** | 82 % | 68 % |

EFFECTS is the slowest scene now. The busiest part took up to 82 % of one processor core, in the version before up to 99 %. The sound output was running, but nobody has listened to it yet.

### On a computer

The console and the graphics driver now work at the same time, on two processor cores. By calculation, load of the busiest part in version 3 of the benchmark, as a share of one processor core at 1512 MHz.
**These numbers are calculated, not measured,** and the graphics chip isn't counted.

| Scene | Version before | This version | Graphics driver, on another core |
|---|---|---|---|
| WORLD | 55 % | **41 %** | 15 % |
| CROWD | 54 % | **41 %** | 14 % |
| EFFECTS | 58 % | **44 %** | 15 % |
| SPLIT | 88 % | **63 %** | 24 % |

- The whole benchmark gave the same 3,300 pictures and the same sound as the version before. Only the result page differs, because it shows measured times.
- A saved state of the version before can be loaded, and goes on with the same pictures.
- No real games were tried.

### First version and original core, on an RG35XX SP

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
- Saving and loading a state and "Restart" worked, also in this version.
- The original core wasn't measured with version 3.

The file in the download ran the whole benchmark (version 3) on a computer, as ARM code in a simulated processor (qemu), and had the right check number `EA819064` in its memory. The drawing was left out in that run.

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Two processor cores:** the orders to the graphics driver are carried out by the program that runs the core, while the emulated console goes on in a thread of its own. No picture comes later than before. **New option "Split Graphics Driver", on from the start.** If a game makes trouble, turn it off and start the game again.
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
