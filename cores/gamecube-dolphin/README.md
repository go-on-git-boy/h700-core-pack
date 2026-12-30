# GameCube: Dolphin for the H700 (work in progress)

[All cores](../../README.md)

[Dolphin](https://github.com/libretro/dolphin) by the Dolphin Emulator Project and the libretro team, at commit
`28d9a231d98ebafd5f75bb5c5842bc2ac1796f55`, plus [h700.patch](h700.patch).

**Version 4, tested on a computer only. It has not run on an RG35XX SP yet.** [test/](test/README.txt) holds a package for that first run. It is not a release.

**In short:** too slow for playing so far. Version 3 ran our GameCube benchmark at about 43 % speed on the handheld, held back by the one thread that runs the game. Version 4 takes work off that thread. How much faster it is there isn't measured. [Notes for core builders](NOTES-FOR-CORE-BUILDERS.md) say what was found.

## What was changed

With the same picture, on by default:

- **Colors of the pixels** (`dolphin_fast_pixel_math`): the console calculates them in whole numbers. The patch does the same steps in floating point, with the same result, and keeps the constants in the chip's fast registers. The scene's pixel program takes 4.0 cycles instead of 8.0, counted by the compiler of Mesa's driver for this chip.
- **Fewer picture loads** (`dolphin_fewer_picture_loads`): the chip draws in small tiles and has to load the old picture whenever a pass doesn't start with a clear. Clears are now put off and done at the start of the next pass, copies between textures and fences no longer split a pass, and a finished picture is shown when the game is done with the pass it is drawing. At the start of our benchmark's first scene a frame loads 2.6 MB instead of 26 MB and stores 13 MB instead of 28 MB, counted in Mesa's driver without the chip.
- Smaller things from the versions before: textures are copied by the graphics chip, and less data is sent for each drawing call.

New in version 4, with the same picture:

- `dolphin_fast_float_moves`: numbers go between single and double precision with one instruction. Special numbers can lose bits, so turn it off if a game breaks.
- `dolphin_fifo_batches`: drawing commands go to the drawing thread in larger pieces.
- `dolphin_sound_thread`: sound is mixed on a thread of its own, and stretched instead of breaking up when the core is slow. The pitch stays the same.
- `dolphin_thread_places`, **off** by default: keeps the game thread on core 3 (`game`), and also the drawing thread on core 2 (`all`).

With another picture, **off** by default:

- `dolphin_rough_pixel_math`: no rounding between the steps. 1.7 cycles instead of 4.0. Most colors are off by a little, mostly less than 10 of 255 steps.
- `dolphin_reduced_resolution` ("Internal Resolution"): 100 % down to 50 % of the original resolution in steps of 5. The old choices above 1x are gone. Faster only when the graphics chip is the limit.

## Tests on a computer

- The whole benchmark (PurMark version 2) ran with the right check number (`DF72F8B4`), and 74 of 74 pictures are identical to version 3.
- The ARM file ran the whole benchmark in an emulator (QEMU), and its check line matches. With and without `dolphin_fast_float_moves`, 71 of 73 pictures are identical, and 14 pixels differ by one step in the other two.
- With the core held at 41 % speed, version 3's sound had 823 gaps in 35 seconds and version 4's had none.
- With Mesa's software driver, told to offer what the handheld's driver offers, so that it gets the same pixel programs.
- **No bought game was tried.**

## Build

On Debian or Ubuntu:

```sh
sudo apt install git cmake ninja-build pkg-config g++-aarch64-linux-gnu libegl-dev
./cores/gamecube-dolphin/build.sh     # result in out/
```

The core needs a C library as new as glibc 2.38, which the handheld's own system doesn't have. It also needs Dolphin's `Sys` folder in the player's system folder, under `dolphin-emu`.

## License

Dolphin and our changes to it: GPL-2.0-or-later ([text](LICENSE)). The source has parts by others under their own licenses, see `Externals` there.

This isn't a release by the makers of Dolphin. Please don't report problems with it to them.
