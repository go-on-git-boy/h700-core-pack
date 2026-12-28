# GameCube: Dolphin for the H700 (work in progress)

[All cores](../../README.md)

[Dolphin](https://github.com/libretro/dolphin) by the Dolphin Emulator Project and the libretro team, at commit
`28d9a231d98ebafd5f75bb5c5842bc2ac1796f55`, plus [h700.patch](h700.patch).

**Tested on: a computer only. This version has not run on an RG35XX SP yet.** [test/](test/README.txt) holds a package for that first run. It is not a release.

**In short:** too slow for playing so far. The version before this one ran our GameCube benchmark at about 28 % speed on the handheld, held back by the graphics chip. This version gives the chip less work. How much faster it is there isn't measured.

## What was changed

With the same picture, on by default:

- **Colors of the pixels** (`dolphin_fast_pixel_math`): the console calculates them in whole numbers. The patch does the same steps in floating point, with the same result, and keeps the constants in the chip's fast registers. The scene's pixel program takes 4.0 cycles instead of 8.0, counted by the compiler of Mesa's driver for this chip.
- **Fewer picture loads** (`dolphin_fewer_picture_loads`): the chip draws in small tiles and has to load the old picture whenever a pass doesn't start with a clear. Clears are now put off and done at the start of the next pass, copies between textures and fences no longer split a pass, and a finished picture is shown when the game is done with the pass it is drawing. At the start of our benchmark's first scene a frame loads 2.6 MB instead of 26 MB and stores 13 MB instead of 28 MB, counted in Mesa's driver without the chip.
- Smaller things from the versions before: textures are copied by the graphics chip, and less data is sent for each drawing call.

With another picture, **off** by default:

- `dolphin_rough_pixel_math`: no rounding between the steps. 1.7 cycles instead of 4.0. Most colors are off by a little, mostly less than 10 of 255 steps.
- `dolphin_reduced_resolution`: 75 % (480x396) or 50 % (320x264) of the original resolution.

## Tests on a computer

- The whole benchmark ran with the right check number (`09408C3B`). Of 65 pictures, 64 are identical to the ones of the original core, and 5 pixels differ in the other one.
- Half the resolution with rough pixel math ran to the end with the right check number too.
- The ARM build started through an emulator (QEMU). A picture of the first scene is identical to the one of the version that ran on the handheld before.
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
