# NextUI / BaseOS launcher

The handheld logs override earlier public-source guesses.

## Device facts

- Kernel: Linux `7.3.1-baseos2+`, mainline, GCC 13.3.0. GPU: Panfrost Mali-G31.
  Mesa 26.2.5 GLES through GBM/EGL.
- Frontend start line, from the live process list:

```
/mnt/SDCARD/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1 \
  --argv0 minarch.elf \
  --library-path /mnt/SDCARD/.userdata/shared/runtime/glibc-2.39:/mnt/SDCARD/.system/h700/lib:/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu \
  /mnt/SDCARD/.system/h700/bin/minarch.elf <core.so> <rom>
```

- PNGC H700 core, kept under the shipped name:
  `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so`
  The device logs' `dolphin_libretro.so` is that PNGC core. Benchmark, PGO,
  and rollback copy another build onto this same path and filename only after
  backing up the original.
- GameCube pak: `/mnt/sdcard/Emus/h700/NGC.pak` (`launch.sh`, `default.cfg`)
- Log: `/mnt/sdcard/.userdata/h700/logs/NGC.txt`
- Saves seen in that log: `/mnt/SDCARD/Saves/NGC/`
- Card paths appear as both `/mnt/sdcard` and `/mnt/SDCARD`.
- Per-game minarch configs, as reported for this firmware:
  `.userdata/.../config/h700/<TAG>-<core>/`. `info.txt` does not list that
  directory. The runner snapshots any `NGC-*` config dir it finds and does not
  write those files.
- `info.txt`, `kernel-now.txt`, `NGC.txt` and the failed-start dmesg contain no
  `python` string. The handheld runner is BusyBox `sh`.
- `NGC.txt` maps the installed PNGC `dolphin_libretro.so` together with
  `libEGL.so.1.0.0`, `libgbm`, `dri_gbm.so`, `libGLESv2.so.2.0.0` and
  `libgallium-26.2.5.so`. This firmware's minarch already ran that PNGC core
  with the GLES stack.

Public LoveRetro minarch still returns true from `SET_HW_RENDER` without filling
the GLES callbacks. The core still refuses a null callback. That public gap is
not the handheld in these logs.

## Current PNGC session in NGC.txt

These numbers are device-reported `H700 waits:` lines from the installed PNGC
core. They are not PurMark results, and they are not stock Dolphin.

In the slower windows the log shows 40.0–43.7 pictures/s, run ahead 1, game
thread busy 84–89% with 12–17% waiting for drawing, and the main thread about
60% busy with about 80% of its time in the drawing loop. The game thread spends
real time waiting on the main/draw thread. That wait is why thread placement,
FIFO batch size, and run-ahead stay separate measurements.

The same log later shows windows near 59 pictures/s. Those later windows are
not the reference used here.

## What to copy

1. Copy `PNGC Bench.pak` to `Tools/h700/` on the card.
2. Put `pngc_device.sh` and `pngc_rollback.sh` in that pak. The installed PNGC
   core stays at `Roms/.card2/.emulators/cores/dolphin_libretro.so`. A candidate
   `dolphin_libretro.so` in the pak, or `PNGC_CORE`, is copied onto that path
   after the original is backed up. The original is restored when the run ends
   unless `PNGC_KEEP_SWAP=1`.
3. Do not replace `Emus/h700/NGC.pak` for a bench run. Snapshot it first if a
   sample launcher is installed. The bench pak starts minarch itself.
4. `pngc_host` remains a fallback (`PNGC_FRONTEND=host`). Whether that host
   opens Mali EGL on the handheld is unverified. The default on this firmware
   is minarch.

## Overrides

Every tested option can be set without RetroArch `--appendconfig` and without
minarch's option menu:

- environment variables `PNGC_REORDER_CODE`, `PNGC_THREAD_PLACES`, and the rest
  listed in the core
- or `pngc-override.cfg` (`PNGC_OVERRIDE_FILE`)

Env wins over the file. The file wins over the frontend.

## Self-finishing runs

PurMark stays on its result page. The core scans guest RAM for `SAME RUN CHECK`
followed by eight hex digits and writes `PNGC_CHECKSUM_OUT`. The BusyBox runner
waits for that file, then stops the frontend. Expected value: `DF72F8B4`.
Whether the result-page digits land in guest RAM on this DOL is unverified on
the handheld. If the file never appears, the run times out and the checksum is
recorded as unavailable, which invalidates the run.

After each live run the runner copies `NGC.txt` next to that run's checksum
and sysfs text. Collection on the handheld is those files under the output
directory. Python is not used there.

## Saves and rollback

The runner snapshots `Saves/NGC`, `Emus/h700/NGC.pak`, `NGC.txt`, and any
`NGC-*` config dir it finds, then restores those copies when the matrix ends.
`pngc_rollback.sh snapshot` copies the installed PNGC core, plus those NextUI
files when given the card root. `pngc_rollback.sh swap` backs that core up,
then copies a candidate onto the same path and filename.
`pngc_rollback.sh restore` puts the original core back.
