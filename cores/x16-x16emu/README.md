# Commander X16: x16emu for the H700

[x16emu](https://github.com/WizzardSK/x16emu-libretro) by Michael Steil, Frank van den Hoef and the X16 community, at commit
`9b492982f078cf3a16583380b485616e953d3ca6`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-x16-x16emu-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

[X16 Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/computers/x16) on the handheld: **97 to 100 % speed**, with 49 to 99 % of one processor core, and the right check number (`6B1C1CB6`).

| Scene | Pictures a second (lowest) in the computer's own time |
|---|---|
| FLIGHT | 20.0 (20) |
| RACE | 30.0 (30) |
| CROWD | 30.0 (30) |
| BATTLE | 14.7 (14) |

The original core wasn't measured on the handheld. **By an older calculation, which came out too low,** it needs 143 to 266 % of a processor core, and this one 27 to 65 %. The measured load was higher than that.

These numbers are from the version before this one, which also showed a small red mark at the edge of the picture. Our own earlier build of this patch ran on the handheld too: 42.3 seconds instead of 42, with at most 99 % of one processor core, and the right check number. The download is a fresh, clean build and hasn't run on the handheld itself.

The newest version, [release 2](release-2/README.md), needs 4 to 23 % of a processor core less by calculation, but it has only been tested on a PC.

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `6B1C1CB6`.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Processor:** a faster way through the computer's instructions.
- **Picture:** whole lines are drawn at once.
- **Sound:** faster mixing.

## Install in RetroArch

1. Unpack the download.
2. Copy `x16emu_h700_libretro.so` to the folder of RetroArch's cores and `x16emu_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Commander X16 (x16emu for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The computer's own `rom.bin` is needed in the folder `x16` of the system folder. It isn't included. You get it with the [official emulator](https://github.com/X16Community/x16-emulator/releases).

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/x16emu_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: BSD-2-Clause ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of x16emu. Please don't report problems with it to them.
