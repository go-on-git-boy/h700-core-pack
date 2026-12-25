# Nintendo 64: Mupen64Plus-Next for the H700, release 3

The next version of our [Nintendo 64 core](../README.md), from the same original:
[Mupen64Plus-Next](https://github.com/libretro/mupen64plus-libretro-nx) by m4xw, gonetz, the Mupen64Plus team and contributors, at commit
`8623e490a8773fcb6c10f424cebbdb0ac44e88ea`, plus [h700.patch](h700.patch). The patch holds all changes, also those of releases 1 and 2.

**[Download](../../../downloads/h700-n64-mupen64plus-next-3.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC only.** It has not run on a handheld yet. Until it has, [release 2](../release-2/README.md) is the one we recommend.

## What is new

On the handheld, release 2 ran the scene SPLIT of the [N64 Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/n64) at only 68 % speed. N64 games send their triangles in many small portions, and the graphics driver needs time for every one.

- **Drawing:** triangles that follow each other without a change of settings are now sent together, in one drawing order.
- Each point also takes less memory on its way to the graphics driver, 52 bytes instead of 88.

## Results

Both tables are for the N64 Benchmark, version 3. Drawing orders for half a picture, counted on a computer:

| Scene | Release 2 | Release 3 |
|---|---|---|
| WORLD | 394 | **48** |
| CROWD | 468 | **63** |
| EFFECTS | 626 | **98** |
| SPLIT | 772 | **94** |

By calculation, load of the busiest part as a share of one processor core at 1512 MHz.
**These numbers are calculated, not measured,** and the graphics chip isn't counted. The calculation uses another graphics driver than the handheld's. That one needs less time for each order, so the gain may be larger on the handheld.

| Scene | Release 2 | Release 3 |
|---|---|---|
| WORLD | 59 % | **55 %** |
| CROWD | 57 % | **54 %** |
| EFFECTS | 63 % | **58 %** |
| SPLIT | 97 % | **88 %** |

- The whole benchmark gave the same 1,233 pictures with release 2 and release 3 on a computer. Only the result page differs, because it shows measured times.
- No real games were tried, and neither was the option "Threaded Renderer".

The file in the download ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and had the right check number (`EA819064`). Drawing was left out in that run, except for the result page.
In shorter runs we compared a picture from WORLD and one from SPLIT with release 2, and they were the same.

## Install, build and license

Install it like [release 1](../README.md#install-in-retroarch). It has the same file name and takes its place. Keep the old file, so that you can go back.

`./build.sh` in this folder builds it, result in `out/n64-release-3/`.

GPL-2.0-or-later ([text](../LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](../THIRD-PARTY-LICENSES.txt).
