# PlayStation Portable: PPSSPP for the H700, release 3

The next version of our [PlayStation Portable core](../README.md), from the same original:
[PPSSPP](https://github.com/hrydgard/ppsspp) by Henrik Rydgård and contributors, at commit
`facf1f401c5fe1cf56c66463352c80ec1f2f7419`, plus [h700.patch](h700.patch). The patch holds all changes, also those of releases 1 and 2.

**[Download](../../../downloads/h700-psp-ppsspp-3.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC only.** It has not run on a handheld yet. Until it has, [release 2](../README.md) is the tested one.

## What is new

On the handheld, release 2 ran the scene WORLD of the [PSP Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/handhelds/psp) at only 58 % speed. It sent about 1,900 drawing orders for each picture, and the graphics driver needs time for every one.

- **Drawing:** objects that differ only in their place are now sent together, up to 24 in one drawing order.
- **New option "Join Draws", on from the start.** If a game draws something in the wrong place, turn it off in the core options and restart.

## Results

Drawing orders in the first 700 pictures of the benchmark (title page and start of WORLD), counted on a computer: **424,752 before, 8,526 now.**

By calculation, load of the emulator in the PSP Benchmark, version 2, as a share of one processor core at 1512 MHz.
**These numbers are calculated, not measured,** and the graphics chip isn't counted. Whether that chip keeps up with WORLD isn't known yet.

| Scene | Drawing part | Main part |
|---|---|---|
| WORLD, Join Draws off | 99 % | 86 % |
| WORLD, Join Draws on | **15 %** | **73 %** |
| CROWD, on | 22 % | 74 % |
| EFFECTS, on | 21 % | 65 % |
| LOGIC, on | 31 % | 73 % |

Don't compare these numbers with the ones on the page of release 2. They come from a newer calculation, which gives higher loads.

- The whole benchmark gave the same 2,432 pictures on a computer with the option on and off.
- 117 programs that draw, from PPSSPP's own tests (pspautotests), gave the same pictures with the option on and off.
- No real games were tried.

The file in the download ran the whole benchmark (version 2) on a computer, as ARM code in a simulated processor (qemu), and had the right check number `CDA7AD13` in its memory. Drawing was left out in that run. In a second run we compared a picture from WORLD, and it was the same with the option on and off.

Release 2's option "Fast Vector Math" is still there and on. It is the one change that isn't exact, see [release 2](../README.md#what-was-changed).

## Install, build and license

Install it like [release 2](../README.md#install-in-retroarch). It has the same file name and takes its place. Keep the old file, so that you can go back.

`./build.sh` in this folder builds it, result in `out/psp-release-3/`.

GPL-2.0-or-later, with a part under GPL-3.0-or-later (libkirk) ([text](../LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](../THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PPSSPP. Please don't report problems with it to them.
