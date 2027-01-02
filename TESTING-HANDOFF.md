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

`DOLPHIN_SRC` must point at a Dolphin tree with the PNGC patches applied, because the reorder unit test compiles `H700Reorder.cpp`. `run_all.sh` looks in `/tmp/pngc-opt-apply-check`, `/tmp/pngc-gles-work/gamecube-dolphin`, and `/tmp/pngc-base`.

The PurMark DOL used here is `GameCube Benchmark.dol`, SHA-256 `05ded90245b755bd8c8939006019cd8be810ef7d20d903844ae588909741f609`. Set `PNGC_DOL` if it is somewhere else.

Expected:

- `host tests: pass`
- `runner tests: pass`
- `fast-float: safe-fast 264 cases, 0 divergences`. The same harness still reports `fast-unsafe cases 264 divergences 62`. A different safe-fast count is a fail. `enabled` means safe-fast.
- `vulkan smoke: pass` when the smoke binary is present and `PNGC_ALLOW_SOFTWARE_GPU=1`.
- GLES and Vulkan runs print `SAME RUN CHECK DF72F8B4` when the PurMark DOL finishes. If the run stops at the frame limit first, the checksum may be absent. Then the frame-hash file must still be non-empty, and the missing checksum is reported as incomplete, not as a pass.
- `summary: pass` only when every required step passed.

A short run on this machine, with `PNGC_EMU_FRAMES=8`, produced that summary. GLES used OpenGL ES 3.2 llvmpipe. The Vulkan core logged `Vulkan via GLES bridge`, started a core-owned llvmpipe device, and presented by readback because dma-buf `vkAllocateMemory` failed on that lavapipe. Both runs wrote 8 frame hashes. Neither short run reached SAME RUN CHECK.

A longer GLES run under qemu wrote 1377 frame hashes in 1200 seconds and still had not written SAME RUN CHECK. That qemu limit was not the only problem. PurMark writes the finished check into a RAM mark `PMRK`, not as ASCII beside the on-screen label. The core now reads that mark. A native x86_64 GLES run of the same patched sources reached SAME RUN CHECK `DF72F8B4`. That run uses JIT64, so ARM64 JIT options are not exercised by it. A qemu-aarch64 GLES run of the final ARM64 core, SHA-256 `9a321af3d0aeb1cf7152b56e6ced5dd5702acfcbf2a6b215517025935cc4d374`, with safe-fast on, also reached `DF72F8B4` in 2819 frames. That run needs a harness timeout above 2400 seconds. A qemu-aarch64 Vulkan run on lavapipe reached the same check in 2774 frames, presenting by readback. Both are emulator results, not handheld results. See `RESULTS-EMU.md`.

The Vulkan core, under this harness, is given a GLES context only. It should log `Vulkan via GLES bridge` or a fallback reason. `PNGC_ALLOW_SOFTWARE_GPU=1` is set by `run_all.sh` and must print a warning. Do not set that variable on the handheld.

The bridge needs `VK_EXT_headless_surface`. Mesa 24.0.5 lavapipe in the first aarch64 sysroot did not advertise it, and the core fell back to GLES. Mesa 25.2 lavapipe did advertise it, and the bridge started.

To wait for the checksum:

```
PNGC_EMU_FRAMES=4000 PNGC_EMU_TIMEOUT=1200 sh test/emu/run_all.sh /tmp/pngc-emu-long
```

Pass: host tests, runner tests, and both cores load and produce frame hashes.
Fail: a core does not load, a unit test fails, or a finished PurMark run writes a checksum other than `DF72F8B4`.

## Handheld

Use the bundle laid out like the SD card. Copy it over the card only after a backup.

The bundle root mirrors the card:

- `Roms/.card2/.emulators/cores/dolphin_libretro.so` is the default GLES core.
- `Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so` is the Vulkan core.
- `Roms/.card2/.emulators/cores/dolphin_libretro.pgo-generate.so` is the PGO generate build. Do not install it over the default name except through the rollback swap.
- `.userdata/shared/pngc-panvk/` is the isolated PanVK prefix.
- `Emus/h700/NGCVK.pak/` selects the Vulkan core.
- `Emus/h700/PNGC Bench.pak/` is the bench pak.
- `harness/` holds the emulator host and `run_all.sh`.
- `MANIFEST.txt` names the source commit and the patches used for each file.

Rollback:

```
sh cores/gamecube-dolphin/benchmark-runner/pngc_rollback.sh snapshot \
  /mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so /tmp/pngc-rollback
```

Restore with the same script and `restore`. Saves are not part of the snapshot.

Install the Vulkan core without touching the GLES file:

```
sh cores/gamecube-dolphin/vulkan/install-core.sh --core dolphin_vulkan_libretro.so --sd /mnt/sdcard
sh cores/gamecube-dolphin/vulkan/install_panvk.sh --from .userdata/shared/pngc-panvk --root /mnt/sdcard
```

### What to test

1. GLES core boots PurMark and writes `DF72F8B4`.
2. Vulkan core with `NGCVK.pak`. The log should say either that the frontend gave a Vulkan context, or `Vulkan via GLES bridge`, or a named fallback to GLES. A black screen with no log line is a fail. If the bridge starts, the log should say `presenting by dma-buf import` or `using readback`.
3. Optimization matrix, one option at a time, then the combinations below.

### Measurement protocol

- Thermal gate: start a window only when the log's temperature is stable. If the device script refuses the window, wait and retry. Do not average a refused window. The default gate is `PNGC_THERMAL_MAX_MC=70000`.
- Window: 60 seconds. `PNGC_WINDOW_SECONDS=60`.
- Repeats: at least 5 valid windows per configuration. `PNGC_REPS=5`.
- Change one option at a time against the baseline.
- Then combinations, in this order: reorder, thread places, PGO, known copy hash, fast routines, translate loops, fast float moves, FIFO batching, run-ahead, graphics profiling.
- Leave `dolphin_skip_draw_wait` off.
- A run is valid only when the checksum is `DF72F8B4`.
- Compare medians. Do not treat one window as a result.

```
PNGC_REPS=5 PNGC_WINDOW_SECONDS=60 \
  sh cores/gamecube-dolphin/benchmark-runner/pngc_device.sh opt-matrix \
  /mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so \
  "/path/GameCube Benchmark.dol" /mnt/sdcard/pngc-bench minarch
```

The Python runner is `pngc_bench.py`. Use `opt-matrix` for the one-at-a-time pass and `vulkan` for the backend compare. A dry run is `PNGC_DRY_RUN=1`.

## Known untested

- No result in this tree was measured on the RG35XX SP.
- The dma-buf present path has not been run on PanVK hardware. Mesa 26.2.5 PanVK source sets `EXT_external_memory_dma_buf`, `EXT_image_drm_format_modifier`, `KHR_external_memory_fd`, `KHR_external_fence_fd`, and `EXT_headless_surface`, and it lists `DRM_FORMAT_MOD_LINEAR`. On qemu lavapipe the bridge started and then fell back to readback. Whether the handheld EGL imports the PanVK dma-buf is untested.
- Explicit sync through `sync_file` and `EGL_ANDROID_native_fence_sync` is untested on the device. lavapipe here did not advertise `VK_KHR_external_fence_fd`, so the emulator used the Vulkan fence wait.
- Loop verify has not been run against PurMark on the device. A 400-frame qemu-aarch64 run finished, matched 399 of 400 baseline hashes, disabled 19 loops after a verify mismatch, and shut down cleanly.
- Fast float `enabled` means safe-fast. The qemu harness reports 0 divergences in 264 cases for safe-fast and 62 for `fast-unsafe`. See `cores/gamecube-dolphin/OPT.md`.
- `PI_FIFO_RESET` / `GXAbortFrame` still drops the gather pipe without `SendWaiting()`. That matches upstream Dolphin and the abort semantics. It was not retested on hardware.
- Short emulator runs of 8 frames do not reach SAME RUN CHECK. The full PurMark runs in `RESULTS-EMU.md` did.

## What to send back

- `summary.txt` from the emulator run
- each `emu-summary.json`, `frame-hashes.txt`, `checksum.txt`, and `pngc-opt.json`
- the host-test log, including the fast-float divergence lines
- from the handheld: the runner JSON, the checksum files, and the core log lines that name the graphics backend
- the rollback path used, and whether restore was tested

Do not send a pictures/s number without the checksum, the window length, the repeat count, and the option set.
