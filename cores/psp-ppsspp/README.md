# PlayStation Portable: PPSSPP for the H700

[PPSSPP](https://github.com/hrydgard/ppsspp) by Henrik Rydgård and contributors, at commit
`facf1f401c5fe1cf56c66463352c80ec1f2f7419`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-psp-ppsspp-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC**

## Results

**It hasn't run on the handheld yet.** The patched core ran [PSP Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/handhelds/psp), version 1, and PPSSPP's own tests (pspautotests) from start to end on a computer, as ARM code in a simulated processor. By calculation, its main part has **16 to 20 % less work** than the original.

The original core reaches a score of 995 of 1000 in version 1 of the benchmark on the handheld. So a gain can only show in heavier games.

The download is a fresh, clean build from the same patch. So far it has only been started on a simulated ARM computer. A whole run is under way.

## What was changed

- **Processor:** the translated code keeps more values in the processor's registers.
- **Sound:** the console's voices are mixed faster.

## Install in RetroArch

1. Unpack the download.
2. Copy `ppsspp_h700_libretro.so` to the folder of RetroArch's cores and `ppsspp_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "PlayStation Portable (PPSSPP for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It needs a program that offers OpenGL ES to cores. PPSSPP's own data files are needed in the folder `PPSSPP` of the system folder, as for the original core ([how to get them](https://docs.libretro.com/library/ppsspp/#bios)).

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/ppsspp_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: GPL-2.0-or-later, with a part under GPL-3.0-or-later (libkirk) ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PPSSPP. Please don't report problems with it to them.
