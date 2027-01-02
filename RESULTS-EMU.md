# Emulator correctness results

These are emulator results. Timings are not performance. Nothing here is a
handheld measurement.

## SAME RUN CHECK

PurMark DOL SHA-256
`05ded90245b755bd8c8939006019cd8be810ef7d20d903844ae588909741f609`.
Expected SAME RUN CHECK `DF72F8B4`.

No named arm64 environment was available, so there is no native ARM64 run.
Three off-device configurations reached the check.

1. Native x86_64. Host `/tmp/pngc_emu_host_x86`, core
   `/tmp/pngc-x86-out/dolphin_libretro.so`, built from the patched GLES
   sources. JIT64, GLES llvmpipe, OpenGL ES 3.2. Defaults: fast float
   safe-fast, FIFO batches on, run-ahead off, skip draw wait off. 2819
   frames, checksum `DF72F8B4`. This validates GX, FIFO, graphics, option
   plumbing, and the guest checksum. It does not execute the ARM64 JIT.

2. qemu-aarch64 GLES, final core. Host `/tmp/pngc_emu_host`, core
   `/tmp/pngc-gles-out/dolphin_libretro.so`, SHA-256
   `9a321af3d0aeb1cf7152b56e6ced5dd5702acfcbf2a6b215517025935cc4d374`.
   JIT ARM64, GLES llvmpipe, OpenGL ES 3.2 Mesa 24.0.5. Same defaults,
   including safe-fast. 2819 frames, 2664 unique frame hashes, checksum
   `DF72F8B4`, exit 0. No invalid guest access and no out-of-range branch.
   This core includes the loop-verify register save and the cache-safe
   state copy. Those paths are off unless translate-loop verify is on.
   The run matched the earlier ARM GLES baseline on 2818 of 2819 frames.
   The harness timeout has to be above 2400 seconds: a 2400-second attempt
   stopped at 2796 frames. Evidence:
   `test/emu/matrix/results/arm64-baseline-final/`. The earlier baseline
   is kept in `test/emu/matrix/results/arm64-baseline/`.

3. qemu-aarch64 Vulkan, final core. Core
   `/tmp/pngc-vulkan-out/dolphin_vulkan_libretro.so`, SHA-256
   `6f8084daf11457f7f6e1a2d63cdee797fc765ecfc747f66b2f0bed6344ae3cdd`.
   The log says `Vulkan via GLES bridge`, device
   `llvmpipe (LLVM 20.1.2, 128 bits)` api 1.4.318. dma-buf export failed
   and present used readback. 2774 frames, 2663 unique hashes, checksum
   `DF72F8B4`, exit 0.
   Frame hashes against the GLES baseline differ because the backends
   present different pixels. The guest checksum is the correctness signal.
   Evidence: `test/emu/matrix/results/vulkan-final/`. The earlier Vulkan
   run is kept in `test/emu/matrix/results/vulkan/`.

## Fast float

The qemu-aarch64 conversion harness reports `fast-unsafe cases 264
divergences 62` and `safe-fast cases 264 divergences 0`. The common
double-to-single path executes 10 instructions, 9 more than one FCVT.
`enabled` means safe-fast. `fast-unsafe` is the old unchecked path.
The harness is a C decision model plus the real FCVT and accurate helpers.
The qemu boots below are what exercise the emitted JIT.

A 300-frame qemu boot of the ARM64 GLES core with safe-fast produced 256
unique hashes and no invalid access. The same core with fast float disabled
produced 257 unique hashes. Four of the 300 hashes differed. A repeated
native baseline matched the first baseline on only 93.5% of frames, so a
small hash difference on llvmpipe is not by itself a failure. The earlier
safe-fast emitter crashed this boot: 7 unique hashes and invalid accesses
around PC `0x80023010`. The cause was a conditional branch across the gap
between near and far JIT code. The fixed emitter keeps conditional branches
inside one buffer and uses an unconditional branch only to cross that gap.

## Matrix

`test/emu/matrix/run_matrix.sh` ran the native x86_64 core on full PurMark,
one option at a time, until SAME RUN CHECK or 4000 frames. Frame-hash match
is against the first baseline. A second baseline matched that first baseline
on 2636 of 2819 frames, 93.5%. Hash match near that band is llvmpipe noise.
The checksum is the correctness result.

| Option | Checksum OK | Frame-hash match % | Notes |
|---|---|---:|---|
| baseline | yes | 100.0 | DF72F8B4, 2819 frames, safe-fast |
| reorder | yes | 97.9 | DF72F8B4. JIT64 does not run the ARM64 reorder pass |
| places-game | yes | 98.2 | DF72F8B4 |
| places-all | yes | 98.2 | DF72F8B4 |
| places-cpu3 | yes | 13.7 | DF72F8B4, but hash match is outside the baseline noise. This VM has 4 cores and the mode pinned the game thread to CPU 3 |
| places-split | yes | 97.9 | DF72F8B4 |
| places-audio0 | yes | 97.8 | DF72F8B4 |
| known-copy | yes | 99.2 | DF72F8B4 |
| known-copy-verify | yes | 97.9 | DF72F8B4 |
| fast-routines | yes | 97.5 | DF72F8B4. The ARM64 replacement path is not this JIT |
| translate-loops | yes | 97.8 | DF72F8B4. ARM64 loop translation is not this JIT |
| translate-loops-verify | yes | 97.8 | DF72F8B4 |
| float-safe | yes | 98.3 | DF72F8B4. x86 does not emit the ARM64 safe-fast sequence |
| float-unsafe | yes | 97.9 | DF72F8B4 |
| float-off | yes | 97.9 | DF72F8B4 |
| fifo-off | yes | 97.9 | DF72F8B4 |
| fifo-128 | yes | 97.9 | DF72F8B4 |
| fifo-512 | yes | 99.2 | DF72F8B4 after the gather pipe was raised to 1024 bytes. The first run aborted with `std::bad_alloc` because the pipe was 512 bytes |
| run-ahead | yes | 97.8 | DF72F8B4, 2821 frames |
| skip-draw-wait | yes | 97.8 | DF72F8B4. Reference only. The option stays off |
| relax-idle | missing | 1.7 | No checksum in 4000 frames. `idle_draw_waits=0`, `idle_draw_skips=16324009`. Leave off |
| vulkan | yes | 0.1 | Not run inside the native x86 matrix. The final qemu lavapipe run reached DF72F8B4 in 2774 frames. Hash match against the GLES baseline is 2/2774 because the presented pixels differ |

Raw rows are in `test/emu/matrix/results/summary-x86.txt`. Per-option
checksums and frame hashes are beside that file.

## ARM64 JIT samples

These are 400-frame qemu-aarch64 GLES runs of the ARM64 core, compared with
the first 400 hashes of the ARM GLES checksum baseline. They stop before
SAME RUN CHECK. A match near 97-100% is the same llvmpipe band as the x86
repeat baseline. None of the finished samples logged an invalid guest access
or an out-of-range branch.

| Option | Frames | Frame-hash match % | Notes |
|---|---:|---:|---|
| default recheck | 400 | 99.8 | 399/400. Core after the loop-verify register save. 355 unique hashes |
| reorder | 400 | 99.8 | 399/400 |
| known-copy | 400 | 99.8 | 399/400 |
| fast-routines | 400 | 99.0 | 396/400 |
| translate-loops | 400 | 99.8 | 399/400. `loops_translated=24` |
| translate-loops-verify | 400 | 99.8 | 399/400. `loops_translated=27`, `loops_verify_fail=19`. Shutdown exit 0 after the cache-safe state copy. The first verify boot segfaulted because the verify calls clobbered loop registers. The next boot finished 400 frames and then aborted on unload with a double free, because a raw `PowerPCState` copy shared the cache lookup-table buffers |
| float-unsafe | 400 | 99.2 | 397/400 |
| float-off | 400 | 96.8 | 387/400 |

`loops_executed` stays 0 unless `dolphin_bench` is on, because that counter
is incremented from the bench hook. The verify mismatches disabled those
loops and the run still matched 399 of 400 baseline hashes.

Sample files are under `test/emu/matrix/results/arm64-*`.

## Draw wait

`dolphin_relax_idle_draw_wait` stayed off except for its own matrix row.
That row failed the checksum. See `SYNC.md`.
