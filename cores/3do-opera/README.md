# 3DO: Opera for the H700

[Opera](https://github.com/libretro/opera-libretro) by the FreeDO team (Alexander Troosh, Maxim Grishin, Allen Wright, John Sammons, Felix Lazarev) and Antonio SJ Musumeci (trapexit), at commit
`ad9d717a44076282f059830ddf52f716bbd844d2`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-3do-opera-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: PC**

## Results

**It hasn't run on the handheld yet.** Its load was calculated, for the [3DO Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/3do):

| Scene | Original, share of one core | This core |
|---|---|---|
| FLIGHT | 71 % | 30 % |
| RACE | 167 % | 70 % |
| CROWD | 159 % | 70 % |
| BATTLE | 150 % | 62 % |

- Such calculations have come out too low before, so the real load may be higher. The heaviest single pictures need 140 to 190 % of a core, so a few may be left out.
- On a computer, the whole benchmark gave exactly the same pictures and sound as the original core. No bought game was tried.

A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `3AF2397F`.

## What was changed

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
