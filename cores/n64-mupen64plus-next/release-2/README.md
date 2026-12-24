# Nintendo 64: Mupen64Plus-Next for the H700, release 2

The next version of our [Nintendo 64 core](../README.md), from the same original:
[Mupen64Plus-Next](https://github.com/libretro/mupen64plus-libretro-nx) by m4xw, gonetz, the Mupen64Plus team and contributors, at commit
`8623e490a8773fcb6c10f424cebbdb0ac44e88ea`, plus [h700.patch](h700.patch). The patch holds all changes, also those of release 1.

**[Download](../../../downloads/h700-n64-mupen64plus-next-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC. It hasn't run on the handheld yet.** Until it has, [release 1](../README.md) is the one we recommend.

## Results

Load of the emulator in [N64 Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/n64), version 3, as a share of one processor core at 1512 MHz.
**This is calculated, not measured.** The graphics chip isn't counted.

| Scene | Release 2 |
|---|---|
| WORLD | 57 % |
| CROWD | 57 % |
| EFFECTS | 63 % |
| SPLIT | 91 % |

For release 1 there is only an older calculation, which came out too low. It gave 61 % for release 1 and 46 % for release 2 in WORLD, and no difference in the other scenes.

So a gain can only show in games like WORLD, which have much of their own program checked again and again.

The file in the download ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and had the right check number (`EA819064`) in its memory. The drawing was left out in that run,
so its pictures weren't looked at.

## What is new

- **Processor:** the check whether a game has changed its own program compares 64 bytes at a time. That is about ten times faster.
- **Repair:** the core switches between two programs of its own. It now keeps the processor's registers d8 to d15 when it does, as the rules for this processor want.

## Install, build and license

Install it like [release 1](../README.md#install-in-retroarch). It has the same file name and takes its place. Keep the old file, so that you can go back.

`./build.sh` in this folder builds it, result in `out/n64-release-2/`.

GPL-2.0-or-later ([text](../LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](../THIRD-PARTY-LICENSES.txt).
