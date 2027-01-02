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

- **About 42 of 60 new pictures a second** (41.96 and 41.99, longest gap about 0.21 s). Those two numbers are from an older test build, not from the current downloadable build. Our version 3 before it reached about 43 % speed.
- The installed PNGC core's own `NGC.txt` log, device-reported and not a PurMark run, shows slower windows at 40.0–43.7 pictures/s with run ahead 1. The card keeps that core as `dolphin_libretro.so`. In those windows the game thread is busy 84–89% and spends 12–17% waiting for drawing. The main thread is about 60% busy and spends about 80% of that in the drawing loop. The game thread waits on the main/draw thread.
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

`dolphin_bench` is the measurement option. It is off from the start. `enabled` or `PNGC_BENCH=1` turns on the lightweight counters. `deep` or `PNGC_BENCH=deep` turns on the diagnostic profiler. `PNGC_BENCH_OUT` is the JSON path. Deep mode also writes a Chrome trace next to that JSON, or to `PNGC_BENCH_TRACE`. A speed baseline that should match the historical pictures a second keeps counters off.

## How to run the measurements

Build the core with `build.sh`. That applies `h700.patch` and then `benchmark.patch`.

```
python3 benchmark-runner/pngc_bench.py mock --out /tmp/pngc-mock --reps 5 --warmup 1
python3 benchmark-runner/test_runner.py
python3 benchmark-runner/pngc_bench.py standard --dol DOL --core dolphin_libretro.so --checksum DF72F8B4 --out ./out --reps 5 --warmup 1
python3 benchmark-runner/pngc_bench.py compare --dol DOL --core dolphin_libretro.so --checksum DF72F8B4 --out ./out-compare --reps 5
python3 benchmark-runner/pngc_bench.py combo --dol DOL --core dolphin_libretro.so --checksum DF72F8B4 --out ./out-combo --reps 5
PNGC_BENCH=deep python3 benchmark-runner/pngc_bench.py diagnostic --dol DOL --core dolphin_libretro.so --checksum DF72F8B4 --out ./out-deep --reps 5
python3 benchmark-runner/pngc_bench.py report --input ./out/pngc-benchmark.json --out ./out
```

On the RG35XX SP, `benchmark-runner/pngc_device.sh` launches RetroArch, or minarch through the firmware loader line, or `pngc_host` as a fallback. It records sysfs clock, thermal and power when those nodes exist. The handheld runner is BusyBox `sh`. `info.txt` lists no Python. NextUI/BaseOS uses `nextui/PNGC Bench.pak` and `pngc-override.cfg`. The installed PNGC core stays `Roms/.card2/.emulators/cores/dolphin_libretro.so`. A test build is copied onto that path only after the original is backed up. This pack does not claim a new handheld measurement.

This firmware's minarch already mapped EGL, GBM and GLES while Dolphin ran. Public NextUI minarch still accepts `SET_HW_RENDER` without filling those callbacks, and the core still refuses a null callback.

## How a baseline feeds the score

The categories stay Runs 10, Faults 15, Speed 25, Stutter 15, Battery 15, Accuracy 20. This milestone does not fill the table.

| Category | Measurement that can feed it |
|---|---|
| Runs | the core starts and PurMark reaches the result page |
| Faults | crashes, hangs, save-state faults already listed for this core |
| Speed | wall-clock from FLIGHT start to the result page, against 42 s at full speed; pictures a second from the runner |
| Stutter | longest frame, p95, p99, late fields from instrumentation or from the runner clock |
| Battery | processor load and, when sysfs has them, clock, temperature and power source; missing sysfs stays unavailable |
| Accuracy | SAME RUN CHECK `DF72F8B4`. The DOL internal score is not used ([PURMARK.md](PURMARK.md)) |

[AUDIT.md](AUDIT.md) names the insertion points. [benchmark-runner/](benchmark-runner/README.md) is the external runner.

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

`./build.sh` gets the original source, puts `h700.patch` and then `benchmark.patch` in, and builds `out/dolphin_libretro.so` with the usual settings. Counters stay off unless `dolphin_bench` or `PNGC_BENCH` is set.
`./build-vulkan.sh` is a separate optional build. It also applies `pngc-vulkan.patch` and writes `out/dolphin_vulkan_libretro.so`. The GLES build still writes `out/dolphin_libretro.so`. On the card that GLES file stays `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so`. Vulkan is selected by the separate file and the `NGCVK.pak` entry, not by renaming the GLES core. See [VULKAN.md](VULKAN.md).
**That build is slower than the download.** The download was also optimised at link time with a recorded profile: see [recipe/](recipe/README.md).
A rebuild is not promised to be the same byte for byte.

A later change that only hides the "Video Info" line at start is not in this file yet. It hasn't run on the handheld.

</details>

## Run the baseline on an RG35XX SP

These steps have not been run on the handheld in this milestone. They are the procedure to follow there.

1. Build the core with `./build.sh`, or apply `pngc-benchmark.patch` to the GitHub pack and then build.
2. Copy `dolphin_libretro.so` and the `.info` file as in Install, and copy Dolphin `Sys`.
3. Unpack PurMark GameCube version 2. Confirm the DOL SHA-256 is `05ded90245b755bd8c8939006019cd8be810ef7d20d903844ae588909741f609` and that the title shows `VERSION 2`.
4. For a speed baseline that can be compared with the historical ~42 pictures/s, leave `dolphin_bench` off. Turn on `dolphin_run_ahead`, `dolphin_reorder_code` and `dolphin_known_copy_hash` if that is the configuration under test. Leave the other test options off.
5. Time the run with a watch from the start of FLIGHT to the result page. SAME RUN CHECK must be `DF72F8B4`. A wrong check invalidates the run. Ignore the DOL internal score.
6. Repeat: one warm-up, then at least five timed runs.
7. For attribution, set `PNGC_BENCH=1` and `PNGC_BENCH_OUT` to a writable path, run again, and keep the JSON. Say in the notes that counters were on.
8. On a computer next to the handheld, run `benchmark-runner/pngc_bench.py` with `--checksum DF72F8B4` and the recorded times, or use mock mode to check the runner itself.

Apply this pack change to the GitHub repo with `git am pngc-benchmark.patch` from the pack root, on the imported `main` history.

## License

Dolphin and our changes to it: GPL-2.0-or-later ([text](LICENSE)). The source has parts by others under their own licenses, see [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt) and `Externals` there.

This isn't a release by the makers of Dolphin. Please don't report problems with it to them.
