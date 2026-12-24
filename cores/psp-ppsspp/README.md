# PlayStation Portable: PPSSPP for the H700

[PPSSPP](https://github.com/hrydgard/ppsspp) by Henrik Rydgård and contributors, at commit
`facf1f401c5fe1cf56c66463352c80ec1f2f7419`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-psp-ppsspp-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC**

## Results

This is release 2. **It hasn't run on the handheld yet.** Release 1 wasn't tried there either.

Load of the emulator in [PSP Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/handhelds/psp), version 2, as a share of one processor core at 1512 MHz. **This is calculated, not measured.** The emulator's parts run side by side, and the graphics chip isn't counted.

| Scene | Release 2, busiest processor core |
|---|---|
| WORLD | **93 %** |
| CROWD | **76 %** |
| EFFECTS | **66 %** |
| LOGIC | **79 %** |

For release 1 there is only an older calculation, which came out too low. It still shows how much less work release 2 has:

| Scene | Main part, release 1 | Release 2 | Drawing part, release 1 | Release 2 |
|---|---|---|---|---|
| WORLD | 88 % | **68 %** | 102 % | **83 %** |
| CROWD | 90 % | **66 %** | 37 % | **32 %** |
| EFFECTS | 66 % | **56 %** | 31 % | **26 %** |
| LOGIC | 82 % | **68 %** | 54 % | **45 %** |

Release 1 had 16 to 20 % less work in its main part than the original core, calculated with version 1 of the benchmark. The original core reaches a score of 995 of 1000 in version 1 on the handheld, so a gain can only show in heavier games.

- PPSSPP's own tests (pspautotests): of 51 programs for processor and sound 46 gave the same results as the original. The other 5 differ only because of "Fast Vector Math", see below, and are the same with it turned off. 117 programs that draw gave the same pictures on a computer.
- The whole benchmark gave the same pictures as the original on a computer.

The file in the download ran the whole benchmark (version 2) on a computer, as ARM code in a simulated processor (qemu), and had the right check number `CDA7AD13` in its memory. The drawing was left out in that run.

## What was changed

- **New option "Fast Vector Math", on from the start:** matrix math uses the handheld's own numbers instead of the PSP's exact rounding. **This is the one change that isn't exact:** the last digits differ from a real PSP. If a game or a replay goes wrong, turn it off in the core options and restart. Then the results are exact as before.
- **Models:** the points of models are unpacked two at a time, in an order that suits this processor.
- **Drawing:** draws that follow each other share their setup, so there are fewer calls to the graphics driver.
- **Processor:** the translated code keeps more values in the processor's registers (since release 1).
- **Sound:** the console's voices are mixed faster (since release 1).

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
