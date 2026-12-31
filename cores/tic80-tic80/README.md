# TIC-80: TIC-80, PurCore build (PTIC80)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[TIC-80](https://github.com/nesbox/TIC-80) by Vadim Grigoruk (nesbox) and contributors, at commit
`ae1195a9d0fbda243bf0ebd861d6876d072a979e`, plus [h700.patch](h700.patch) and, for the Lua in it, [h700-lua.patch](h700-lua.patch).

**[Download](../../downloads/h700-tic80-tic80-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed on the handheld, 43 % of a processor core on average. By calculation the usual core needs 73 to 116 %. The gain is for games in Lua, Moonscript and Fennel.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 57 | **77** | **at least 69** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 10 | 10 | 10 |
| Speed, up to 25 | 19 | 25 | 25 |
| Stutter, up to 15 | 0 | 9 | – |
| Battery, up to 15 | 5 | 10 | 11 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. "At least": a part wasn't measured and got no points.

Still to gain: Saved states. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [TIC-80 Engine Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/tic80), version 2.

**On an RG35XX SP:** full speed in the whole benchmark, 42.5 seconds instead of 42.0, and the right check number (`C37E5E47`). Load of one processor core: 43 % on average, up to 70 % of the clock at that moment. The time was taken from pictures of the screen, to about half a second. The usual core wasn't measured there. Nobody has listened to the sound.

By calculation, load as a share of one processor core at 1512 MHz, average of 20 pictures, the slowest picture in brackets. **These numbers are calculated, not measured.**

| Scene | Usual core | This core |
|---|---|---|
| FLIGHT | 116 % (140) | **56 %** (67) |
| RACE | 113 % (117) | **50 %** (53) |
| CROWD | 85 % (94) | **47 %** (50) |
| BATTLE | 73 % (84) | **46 %** (57) |

- By this calculation the usual core is too slow for the first two scenes, and this one runs all four at full speed.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,100 pictures and the sound were exactly the same as from the original source, with the right check number `C37E5E47`.
- **The gain is for games written in Lua,** and in Moonscript and Fennel, which become Lua. Most TIC-80 games are in Lua. For JavaScript, Python, Wren, Squirrel and WebAssembly only the drawing got faster.
- 17 demo programs of TIC-80 with button presses, 10 programs that draw random things, and about 1,450 random Lua programs gave the same results in both cores.
- **Saved states don't bring the game back,** as in the usual core: a state holds only the 1 KB that a game saves for itself. That works as before.
- **No games of other people were tried,** apart from the demos.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Lua translator:** a function that was called more than three times is turned into ARM code. Everything unusual still goes through the normal interpreter. Where the system doesn't allow programs in memory, all of it does.
- **Memory:** small Lua objects come from lists of free blocks.
- **Drawing:** triangles, rectangles, lines and sprites write their points directly. The finished picture is put together 16 points at a time.

## Install in RetroArch

1. Unpack the download.
2. Copy `tic80_h700_libretro.so` to the folder of RetroArch's cores and `tic80_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "TIC-80 (TIC-80 for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed. It opens `.tic` files.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/tic80_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: MIT, with parts under other free licenses ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of TIC-80. Please don't report problems with it to them.
