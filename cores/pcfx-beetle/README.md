# NEC PC-FX: Beetle PC-FX for the H700

[Beetle PC-FX](https://github.com/libretro/beetle-pcfx-libretro) by the Mednafen team and the libretro contributors, at commit
`c1650bad5fbdcc3c3ccd45e29e3983e1ccf16cff`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-pcfx-beetle-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

[PC-FX Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/pcfx), version 2, on the handheld: **97 to 99 % speed** in every scene, with 57 to 95 % of one processor core, and the right check number (`969C429F`).

| Scene | Pictures a second (lowest) in the console's own time |
|---|---|
| FLIGHT | 30.0 (30) |
| RACE | 30.0 (30) |
| CROWD | 30.0 (30) |
| BATTLE | 15.0 (15) |

The original core wasn't measured on the handheld. **By an older calculation, which came out too low,** for version 1 of the benchmark, it needs 87 to 100 % of a processor core, and this one 63 to 77 %.

Some figures in the scene CROWD showed thin horizontal strips on the handheld. We don't know yet if the emulator or the screenshot did that.

The newest version, [release 2](release-2/README.md), needs about 9 to 13 points less of a processor core by calculation, but it has only been tested on a PC.

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `969C429F`.

The file that ran on the handheld was an earlier build from the same patch, which also wrote its speed into a log. The download is a fresh, clean build without that and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Picture:** layers are mixed with the processor's vector unit, and the turning background is drawn faster.
- **Processor:** loops in which a game only waits are skipped.
- **Sound:** faster mixing. It differs from the original by at most 1 step of 32768.
- **Two faults fixed:** without `pcfx.rom` the core no longer crashes, and after a reset all rows of the characters are decoded.

## Install in RetroArch

1. Unpack the download.
2. Copy `mednafen_pcfx_h700_libretro.so` to the folder of RetroArch's cores and `mednafen_pcfx_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "NEC PC-FX (Beetle PC-FX for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The console's own `pcfx.rom` is needed in the system folder. It isn't included, and you can't get it here. For our benchmark, the small start file in its download is enough.

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/mednafen_pcfx_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Beetle PC-FX. Please don't report problems with it to them.
