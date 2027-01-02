# PNGC testing handoff

This note is for the agent that will run the tests. Nothing in this repository is a handheld measurement. Do not report emulator numbers as device results.

The default GLES core stays `dolphin_libretro.so` at `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so`. The Vulkan core is `dolphin_vulkan_libretro.so`, selected by `NGCVK.pak`. Do not rename the GLES core. Do not replace the kernel, `libmali`, or the system EGL.

`skip_draw_wait` stays off for every measurement.

## Order

1. Emulator, on this machine or in the container in `test/emu/`.
2. Handheld, only after the emulator run has a summary.
3. Send the JSON files listed at the end.

## Emulator

Read `test/emu/README.md`.

```
sh test/emu/run_all.sh /tmp/pngc-emu-out
```

Expected:

- `host tests: pass`
- `runner tests: pass`
- `fast-float cases 264 divergences 62` in the host-test log. Those divergences are the recorded result of the fast path. A different count is a fail.
- GLES and Vulkan runs print `SAME RUN CHECK DF72F8B4` when the PurMark DOL finishes. If the run stops at the frame limit first, the checksum may be absent. Then the frame-hash file must still be non-empty, and the missing checksum is reported as incomplete, not as a pass.
- `summary: pass` only when every required step passed.

The Vulkan core, under this harness, is given a GLES context only. It should log `Vulkan via GLES bridge` or a fallback reason. `PNGC_ALLOW_SOFTWARE_GPU=1` is set by `run_all.sh` and must print a warning. Do not set that variable on the handheld.

Pass: host tests, runner tests, and both cores load and produce frame hashes.
Fail: a core does not load, a unit test fails, or a finished PurMark run writes a checksum other than `DF72F8B4`.

## Handheld

Use the bundle laid out like the SD card. Copy it over the card only after a backup.

Rollback:

```
sh cores/gamecube-dolphin/benchmark-runner/pngc_rollback.sh snapshot \
  /mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so /tmp/pngc-rollback
```

Restore with the same script and `restore`. Saves are not part of the snapshot.

### What to test

1. GLES core boots PurMark and writes `DF72F8B4`.
2. Vulkan core with `NGCVK.pak`. The log should say either that the frontend gave a Vulkan context, or `Vulkan via GLES bridge`, or a named fallback to GLES. A black screen with no log line is a fail.
3. Optimization matrix, one option at a time, then the combinations below.

### Measurement protocol

- Thermal gate: start a window only when the log's temperature is stable. If the device script refuses the window, wait and retry. Do not average a refused window.
- Window: 60 seconds.
- Repeats: at least 5 valid windows per configuration.
- Change one option at a time against the baseline.
- Then combinations, in this order: reorder, thread places, PGO, known copy hash, fast routines, translate loops, fast float moves, FIFO batching, run-ahead, graphics profiling.
- Leave `dolphin_skip_draw_wait` off.
- A run is valid only when the checksum is `DF72F8B4`.
- Compare medians. Do not treat one window as a result.

The device runner is `cores/gamecube-dolphin/benchmark-runner/pngc_device.sh`. The Python runner is `pngc_bench.py`. Use `opt-matrix` for the one-at-a-time pass and `vulkan` for the backend compare.

## Known untested

- No result in this tree was measured on the RG35XX SP.
- The dma-buf present path has not been run on PanVK hardware. Mesa 26.2.5 PanVK advertises `VK_EXT_external_memory_dma_buf`, `VK_EXT_image_drm_format_modifier`, and `VK_EXT_headless_surface`. Whether the handheld EGL imports that dma-buf is untested.
- Explicit sync through `sync_file` and `EGL_ANDROID_native_fence_sync` is untested on the device. The fallback is a Vulkan fence wait.
- Loop verify has not been run against PurMark on the device.
- Fast float moves are on by default and are not bit-exact. See `cores/gamecube-dolphin/OPT.md`.
- `PI_FIFO_RESET` / `GXAbortFrame` still drops the gather pipe without `SendWaiting()`. That matches upstream Dolphin and the abort semantics. It was not retested on hardware.

## What to send back

- `summary.txt` from the emulator run
- each `emu-summary.json`, `frame-hashes.txt`, `checksum.txt`, and `pngc-opt.json`
- the host-test log, including the fast-float divergence lines
- from the handheld: the runner JSON, the checksum files, and the core log lines that name the graphics backend
- the rollback path used, and whether restore was tested

Do not send a pictures/s number without the checksum, the window length, the repeat count, and the option set.
