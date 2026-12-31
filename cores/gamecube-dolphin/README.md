# GameCube: Dolphin, PurCore build (PNGC)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Dolphin](https://github.com/libretro/dolphin) by the Dolphin Emulator Project and the libretro team, at commit
`28d9a231d98ebafd5f75bb5c5842bc2ac1796f55`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-gamecube-dolphin-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP.** Work in progress: too slow for full speed.

<!-- score -->
**In short:** Work in progress. Our benchmark runs at about 42 of 60 pictures a second on the handheld, so it is too slow for full speed. No bought game tried.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | – | **–** | **–** |
| Runs, up to 10 | – | – | – |
| Faults, up to 15 | – | – | – |
| Speed, up to 25 | – | – | – |
| Stutter, up to 15 | – | – | – |
| Battery, up to 15 | – | – | – |
| Accuracy, up to 20 | – | – | – |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. It has no number there yet. The original has no fair number yet. This version has no number from a computer.

Still to gain: Speed: about 42 of 60 pictures a second in our benchmark on the handheld. No bought game tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results on an RG35XX SP

With our [GameCube Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/gamecube), version 2, and the three options below on:

- **About 42 of 60 new pictures a second** (41.96 and 41.99, longest gap about 0.21 s), measured with a build a few fixes older than the download. Our version 3 before it reached about 43 % speed.
- The build one fix older than the download ran the whole benchmark with the right check number (`DF72F8B4`).
- With the download itself: going on from a saved state worked three times out of three, without the purple flash it had before. Its speed and check number weren't measured.
- **No bought game was tried by us.** Nobody compared the sound with a real console.

## Options to switch on

All three are off from the start:

| Option | What it does |
|---|---|
| `dolphin_run_ahead` = `enabled` | The game goes on while the last picture is still being shown, by at most one picture. |
| `dolphin_reorder_code` = `enabled` | The translated code of the game is put into an order that suits this processor (Cortex-A53). |
| `dolphin_known_copy_hash` = `enabled` | A screen copy that the core made itself isn't read back to check it. |

`dolphin_auto_cpu_clock`, `dolphin_skip_draw_wait`, `dolphin_translate_loops`, `dolphin_fast_routines` and `dolphin_wait_log` are tests. Leave them off.

## What else was changed

- **Graphics:** pixel colors are calculated in floating point with the same result (4.0 cycles instead of 8.0, counted by the compiler of the graphics driver), far less of the old picture is loaded and stored again, textures are copied by the graphics chip.
- **Processor:** faster conversion between single and double numbers (`dolphin_fast_float_moves`, on from the start; turn it off if a game breaks). Drawing commands go to the drawing thread in larger pieces.
- **Sound** is mixed on a thread of its own and stretched instead of breaking up when the core is slow.
- **Repairs:** drawing data could be lost with the larger pieces. "Restart" now starts self-made programs again. Going on from a saved state now works in NextUI's player.

[Notes for core builders](NOTES-FOR-CORE-BUILDERS.md) say what was found on the way.

## Install in RetroArch

1. Unpack the download.
2. Copy `dolphin_h700_libretro.so` to the folder of RetroArch's cores and `dolphin_h700_libretro.info` to its core info folder. The core that is already there stays as it is.
3. Copy Dolphin's `Sys` folder ([Data/Sys](https://github.com/libretro/dolphin/tree/28d9a231d98ebafd5f75bb5c5842bc2ac1796f55/Data/Sys) of the source) into RetroArch's system folder, as `dolphin-emu/Sys`.
4. Choose Load Core, then "GameCube (Dolphin for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**This file needs glibc 2.38 or newer and OpenGL ES 3.** The handheld's own system has an older glibc, so it needs a system such as ours or a firmware with a newer one.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source, puts the patch in, and builds `out/dolphin_libretro.so` with the usual settings.
**That build is slower than the download.** The download was also optimised at link time with a recorded profile: see [recipe/](recipe/README.md).
A rebuild is not promised to be the same byte for byte.

A later change that only hides the "Video Info" line at start is not in this file yet. It hasn't run on the handheld.

</details>

## License

Dolphin and our changes to it: GPL-2.0-or-later ([text](LICENSE)). The source has parts by others under their own licenses, see [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt) and `Externals` there.

This isn't a release by the makers of Dolphin. Please don't report problems with it to them.
