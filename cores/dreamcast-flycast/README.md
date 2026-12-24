# Dreamcast: Flycast for the H700

[Flycast](https://github.com/flyinghead/flycast) by flyinghead and contributors, at commit
`6c97987589022eb883dcdc02c02ed69f1c44d247` (21 December 2026), plus [h700.patch](h700.patch).

**Tested on: RG35XX SP.** A newer version, [update 7](update-7/README.md), has only been tested on a computer so far.

## Results on an RG35XX SP

| Game | First test builds | Later test build | Released build, as seen by its player |
|---|---|---|---|
| Tony Hawk's Pro Skater 2 | 35-39 % speed, 5-6 pictures a second | 99 % speed, 30 pictures a second | No slowdown seen |
| Marvel vs. Capcom 2 | 99 % speed, about 39 pictures a second | 98 % speed, 51 pictures a second | No slowdown seen |

Measured with the released build:

| Game | Result |
|---|---|
| [Dreamcast Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/dreamcast), version 1 | Score **993** of 1000. All four scenes at 99 % speed, 59.5 pictures a second (lowest 56). Version 2, which is much harder, hasn't been run on the handheld yet |
| Mat Hoffman's Pro BMX | **Still slows down:** 21 to 28 pictures a second while riding, and 13 at 81 % speed in the heaviest spot |

The numbers in the first table were measured on the handheld, on different days and in different scenes. The first test builds already had some of
the changes, and the original Flycast wasn't measured. The last column is what the handheld's owner saw while playing. All of this was on our own system with the open graphics driver (Mesa Panfrost). See the
[main page](../../README.md) for other firmwares.

## Install in RetroArch (Knulli, muOS, ROCKNIX and others)

1. Download [h700-dreamcast-flycast-1.zip](../../downloads/h700-dreamcast-flycast-1.zip) ("Download raw file" on that page) and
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
- **Processor:** shorter translated code for 64-bit ARM, reordered for the Cortex-A53. While a game only waits, time passes at
  once and costs nothing.
- **Sound:** silent channels are skipped, and common cases take a shorter way. The samples stay the same.
- **Keep Full Speed** (core option, on by default): when a scene is too much, the emulated processor gets slower. The game then
  draws fewer pictures, but its speed and sound stay right.
- **Left-out pictures** (Auto Skip Frame): only if the graphics are what is late.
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

## Source of the released build

`./build.sh` makes the core from the original source and the patch. The result was compared with the released file: all code of
the emulator is the same, instruction for instruction. Only the C++ standard library in it was compiled with other settings, so
the checksums differ.

License of the core and of our changes to it: GPL-2.0-or-later ([text](LICENSE)). The libraries in it: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).
