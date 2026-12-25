# 3DO: Opera for the H700

[Opera](https://github.com/libretro/opera-libretro) by the FreeDO team (Alexander Troosh, Maxim Grishin, Allen Wright, John Sammons, Felix Lazarev) and Antonio SJ Musumeci (trapexit), at commit
`ad9d717a44076282f059830ddf52f716bbd844d2`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-3do-opera-2.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

This is release 2. **On the handheld it ran the whole [3DO Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/3do) at 99 % speed:** 42.4 seconds instead of 42.0, with 15 pictures a second in the console's own time in every scene, as it should be. The check number was right. The busiest part of the emulator took up to 51 % of one processor core. The time was taken from pictures of the screen, to about half a second.

- The sound output was running, but nobody has listened to it yet.
- Neither the original core nor release 1 was measured there. No bought game was tried.

How much work release 2 saves, by calculation: load of the emulator in the [3DO Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/3do) as a share of one processor core at 1512 MHz, for the busiest core. **These numbers are calculated, not measured.**

| Scene | Release 1, average | Release 2, average | Release 1, slowest pictures | Release 2, slowest pictures |
|---|---|---|---|---|
| FLIGHT | 32 % | **29 %** | 32 % | **30 %** |
| RACE | 74 % | **52 %** | 170 % | **91 %** |
| CROWD | 71 % | **52 %** | 163 % | **102 %** |
| BATTLE | 66 % | **47 %** | 142 % | **77 %** |

- Two more processor cores help with the picture. They need 6 to 10 % on average.
- Above 100 % the handheld can't keep up, so by this calculation a few pictures in CROWD could be late.
- An older and less exact calculation gave 71 to 167 % for the original core, where release 1 had 30 to 70 %.
- On a computer, the whole benchmark gave exactly the same pictures and sound as the original core.

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `3AF2397F`.

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Several processor cores, new in release 2:** long lists of things to draw are shared by up to three cores. The option "CEL Engine Threads" sets how many. The picture is the same with any number.
- **Order of the program, new in release 2:** [profile.txt](profile.txt) tells the compiler which lines run most. It changes no result.
- **Picture:** decoded textures are kept and whole rows are drawn at once (not in the high resolution mode).
- **Sound:** the sound chip's programs are decoded once and kept.
- **Processor:** common instructions run in one tight loop, and the timers are counted together.

## Install in RetroArch

1. Unpack the download.
2. Copy `opera_h700_libretro.so` to the folder of RetroArch's cores and `opera_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "3DO (Opera for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS is needed for our benchmark: the core has a small start program of its own. For other games see the page of the original.

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/opera_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

**No commercial use.** The license of FreeDO, which Opera is made from, forbids every commercial use without its owners' approval, and asks for full credits: Alexander Troosh, Maxim Grishin, Allen Wright, John Sammons, Felix Lazarev, Antonio SJ Musumeci (trapexit). So this core **may not be bundled with anything that is sold**. The same holds for our changes. Text: [LICENSE](LICENSE). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Opera. Please don't report problems with it to them.
