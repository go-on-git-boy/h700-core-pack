# PNGC audit for a measurement-first baseline

This note records where the H700 Dolphin core spends time and where lightweight
counters can sit. It does not change emulation. Instrumentation lives in
`benchmark.patch`, applied after `h700.patch`. Counters stay off unless
`dolphin_bench=enabled` or `PNGC_BENCH=1`. Deep mode is separate:
`dolphin_bench=deep` or `PNGC_BENCH=deep`.

Pinned Dolphin: `28d9a231d98ebafd5f75bb5c5842bc2ac1796f55` from
`https://github.com/libretro/dolphin`, plus `h700.patch`.

Build: `build.sh` cross-compiles aarch64 with `-mcpu=cortex-a53`. The download
in `recipe/` is a separate profile-guided link. A rebuild is not promised to
match that binary.

Historical handheld result (README): PurMark about 41.96–41.99 pictures/s,
longest gap about 0.21 s. Those numbers are from an older test build, not from
the current downloadable build. This milestone does not claim a new device
measurement.

Installed PNGC core log, device-reported in `NGC.txt` and not from PurMark: slower
windows at 40.0–43.7 pictures/s, run ahead 1, game thread busy 84–89% with
12–17% waiting for drawing, main thread about 60% busy with about 80% in the
drawing loop. The game thread waits on the main/draw thread. Thread placement,
FIFO batching, and run-ahead are measured against that wait.

## Threads

| Thread | Work |
|---|---|
| CPU / game thread | JIT of PowerPC, gather pipe, hardware |
| GPU / drawing thread (`RunGpuLoop` on the libretro thread in dual core) | FIFO decode, GX, present |
| Sound thread (`SoundThread.cpp`) | mix, stretch, hand samples to the frontend |
| Libretro `retro_run` | starts a field, then runs the GPU loop |

Existing coarse log: `dolphin_wait_log` writes `H700 waits:` every 150 pictures
(`DolphinLibretro/Main.cpp` `LogWaits`). It uses `H700.h` atomics for game-thread
busy / paused / waiting-for-drawing. That log is stderr text, not a sample
buffer, and it is a separate option.

## JIT dispatch and translation

| Site | File | Role |
|---|---|---|
| Dispatcher | `PowerPC/JitArm64/JitAsm.cpp` | looks up a block and branches to it; linked blocks skip the dispatcher |
| Compile | `PowerPC/JitArm64/Jit.cpp` `Jit()` / `DoJit()` | translates one block; `originalSize` is set in `JitCache.cpp` `FinalizeBlock` |
| Run | `JitArm64::Run()` | enters `enter_code` |
| x86 (host builds) | `PowerPC/Jit64/Jit.cpp` | same shape |

Insertion (bench on only):

- `DoJit`: one C call at block entry, `H700Bench::OnJitBlock`. Counts executed
  blocks, guest PowerPC instructions (`originalSize`), and host bytes / AArch64
  words (`near` + `far` ranges). Guest and host counts stay separate.
- `Jit()`: wall time around `DoJit` is translation time.
- `Run()`: wall time inside the JIT is execution time.

Dolphin's own `JitBlock::ProfileData` is unused here. It is also a per-block C
call, and it is off unless JIT profiling is enabled.

`dolphin_translate_loops` (`H700Loop.cpp`) can compile a whole loop as one
piece. Those loops still return through the same block cache, so the block
counter still fires when a compiled loop block runs. A loop that stays inside
its own back-edge is one block entry per dispatcher visit, same as any other
block.

## FIFO and GX submission

| Site | File | Role |
|---|---|---|
| Gather pipe | `HW/GPFifo.cpp` `UpdateGatherPipe` | 32-byte pieces, or up to 256 bytes when `dolphin_fifo_batches` is on |
| GPU consume | `VideoCommon/Fifo.cpp` `RunGpuLoop` | reads up to 2048 bytes per step when batches are on |
| Producer wait | `Fifo.cpp` `FlushGpu` | game thread waits for the drawing thread; already timed when wait-log is on |
| Draw | `VideoCommon/VertexManagerBase.cpp` `OnDraw` / `Flush` | draw count and CPU time in `Flush` |
| Textures | `VideoCommon/TextureCacheBase.cpp` `CreateTextureEntry` | one upload per new cache entry |

FIFO bytes and batches are counted on the game thread in `UpdateGatherPipe`.
Producer wait is the time in `FlushGpu`. Consumer wait is GPU-loop time when
the FIFO distance is already zero (the drawing thread has nothing to read).

`gx_submit_ns` is CPU time in `VertexManagerBase::Flush`. It is not GPU time.

## Video present

`VideoCommon/Present.cpp` `ShowXFB` is the present path. Libretro OGL may still
present a duplicate XFB so a frame is produced. `H700Bench::OnPresent` records
both new and duplicate presents.

GPU hardware time: `OGLGfx.cpp` probes `GL_EXT_disjoint_timer_query` or desktop
`GL_ARB_timer_query` / GL 3.3 `GL_TIME_ELAPSED`. If the query is missing or
disjoint, `gpu_timer_ns` stays 0 and `gpu_time_kind` is `proxy_gpu_thread_cpu`.
The proxy is GPU-thread CPU time in `RunGpuLoop`. It is never written into
`gx_submit_ns` or `gpu_timer_ns`.

The handheld Panfrost driver may or may not expose the timer extension. The
export labels whichever path ran.

## Audio

| Site | File | Role |
|---|---|---|
| Mix | `AudioCommon/Mixer.cpp` `Mixer::Mix` | mix time |
| Sound thread | `DolphinLibretro/SoundThread.cpp` | if the thread is playing and a step gets zero new samples, that is an underrun |

`dolphin_sound_thread` defaults on in this core. Mix still goes through
`Mixer::Mix`.

## PNGC options and where they live

| Option | Default | Where it is read / applied |
|---|---|---|
| `dolphin_run_ahead` | off | `Boot.cpp` → `MAIN_RUN_AHEAD`; `Main.cpp` `retro_run`; `Core.cpp` `HandOverField`; `Fifo.cpp` `FlushGpu` |
| `dolphin_reorder_code` | off | `Boot.cpp` → `MAIN_REORDER_CODE`; `JitArm64/Jit.cpp` after `DoJit`; `H700Reorder.cpp` |
| `dolphin_known_copy_hash` | off | `Boot.cpp` sets `g_h700_known_copy_hash`; `TextureCacheBase.cpp` XFB hash |
| `dolphin_fast_float_moves` | **on**, meaning safe-fast | `Boot.cpp` reads the string and calls `SetFrontendFastFloat`. `enabled` and `safe-fast` keep FCVT for ordinary values. `fast-unsafe` is the old unchecked path. `disabled` is the accurate conversion. Also clears `MAIN_ACCURATE_FMADDS` while the option is on. |
| `dolphin_translate_loops` | off | `Boot.cpp` → `MAIN_TRANSLATE_LOOPS`; `H700Loop.cpp` `H700CompileLoop` |
| `dolphin_fast_routines` | off | `Boot.cpp` → `MAIN_FAST_ROUTINES`; `H700Routines.cpp` `NewField` |
| `dolphin_skip_draw_wait` | off | `Boot.cpp` → `MAIN_SKIP_DRAW_WAIT`; `H700Routines.cpp` patches libogc `GX_DrawDone` |
| `dolphin_auto_cpu_clock` | off | `Main.cpp` `retro_run` → `H700AutoCpuClock` (not a `Config::Info`; read from the core option each frame) |
| `dolphin_fifo_batches` | **on** | `Boot.cpp` → `MAIN_FIFO_BATCHES`; `GPFifo.cpp` `Init`; `Fifo.cpp` consume size; JIT gather-pipe checks |
| `dolphin_wait_log` | off | `Boot.cpp` → `MAIN_WAIT_LOG`; `Main.cpp` `LogWaits` |
| `dolphin_thread_places` | disabled | `Boot.cpp` → `MAIN_THREAD_PLACES` |
| `dolphin_bench` | off | `Boot.cpp` reads `disabled` / `enabled` / `deep`. `PNGC_BENCH=1` enables light mode. `PNGC_BENCH=deep` enables deep mode. `PNGC_BENCH_OUT` sets the JSON path. Deep mode also writes a Chrome trace. |

README "three options" for a handheld run: `dolphin_run_ahead`,
`dolphin_reorder_code`, `dolphin_known_copy_hash`. Leave the test options off
for a baseline.

## Deep diagnostic mode

Deep mode is off unless requested. Light mode stays the Phase 1 counters.
Deep hooks return immediately when `H700Bench::Deep()` is false. Blocks
compiled while deep is off keep the original helper calls.

| Area | Insertion | What is recorded |
|---|---|---|
| JIT blocks | `OnJitBlock` | per-block exec count, guest instructions, host bytes; host time sampled every 64 blocks, not a timer around every block |
| Translate | `Jit()` after `DoJit` | translate time and count per block |
| Cache | `JitTrampoline`, `InvalidateICacheInternal`, `ClearCache` | misses, invalidations, flushes; hits are later executions of an address already seen |
| Helpers | `ReadFromJit` / `WriteFromJit`, interpreter fallback, exception check | time and count. `cdts` is assembly and is not timed |
| FIFO | gather pipe, `FlushGpu`, GPU loop idle | bounded ring of batch, wait and stall events |
| Graphics | vertex load, GX decode, texture decode, EFB/XFB copy, submit | stage timers. GPU time is a timer query when present, otherwise the GPU-thread CPU proxy |
| Threads | `SampleThread` | `CLOCK_THREAD_CPUTIME_ID` vs wall, wait = wall minus CPU, context switches from `getrusage(RUSAGE_THREAD)` |
| Memory | `CopyToEmu` / `CopyFromEmu`, texture temp growth | copy bytes and allocation bytes |

Export is JSON plus a Chrome trace-event file after the run. Hot paths do not
write files. Deep JSON includes counter increments, increments per field, and
a start-of-run calibration of increment cost.

This milestone did not run deep mode on the handheld. The insertion points
above are where the profiler records; they are not device findings.

## Optional Vulkan backend

`pngc-vulkan.patch` is applied only by `build-vulkan.sh`, after `benchmark.patch`.
The GLES build does not apply it, and still produces `dolphin_libretro.so`.
The Vulkan build is the separate file `dolphin_vulkan_libretro.so`. On the Vulkan core, deep mode can record GPU
time from Vulkan timestamp queries when the device supports them. Otherwise the
GPU time stays a labeled proxy. Driver route, frontend limits, and what is
verified versus assumed are in `VULKAN.md`. No handheld Vulkan measurement is
claimed.

## What instrumentation does not do

- No per-instruction timers.
- No file I/O on the hot path. Samples go into a 16384-slot ring; JSON is
  written at `retro_unload_game` / `retro_deinit`.
- Off path: `H700Bench::g_on` stays false, JIT blocks are compiled without the
  extra call, and hooks return immediately. Deep-only helper wrappers are not
  emitted unless deep mode is on at compile time.
- Instrumentation on has a cost (one call per JIT block). Speed baselines that
  must match the historical pictures/s should run with counters off. Attribution
  runs turn counters on and say so in the JSON.

## Score categories (unchanged)

The README still uses Runs 10, Faults 15, Speed 25, Stutter 15, Battery 15,
Accuracy 20. How the new measurements feed those categories is in
`README.md` under "How a baseline feeds the score". This milestone does not
assign points.
