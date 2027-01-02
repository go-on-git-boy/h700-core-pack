# Guest hot-path profile

This is an emulator profile. Guest-side counts are meaningful. Host timings
are not performance, and none of these numbers are handheld results.

## How it was run

`PNGC_MATRIX_ARCH=aarch64 test/emu/matrix/run_profile.sh` ran the four
PurMark PART builds for 900 frames each, with `dolphin_bench=deep`, under
qemu-aarch64. The core was the final ARM64 GLES build, SHA-256
`9a321af3d0aeb1cf7152b56e6ced5dd5702acfcbf2a6b215517025935cc4d374`.
PART builds repeat one scene and never write SAME RUN CHECK.

A native x86_64 JIT64 profile of the same PART builds is kept under
`test/emu/matrix/profile/`. The hottest guest addresses and the FIFO
histogram matched the ARM64 profile. Slowmem, interpreter fallback, and
draw-count maxima did not, so the tables below are the ARM64 counts.

Helper counts are call counts, not a flag on each block. The slowmem figure
below is `slow_read + slow_write`. The per-block fraction is that call count
divided by executed JIT blocks.

## Per scene

| Scene | Unique blocks | Draws/field mean | Draws max | Executed blocks | Slowmem calls | Interp fallbacks | Slowmem / block | Interp / block | FIFO 129-256 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| PART 0 FLIGHT | 1344 | 84.10 | 105 | 222461027 | 323729 | 8896 | 0.001455 | 0.000040 | 96.72% |
| PART 1 RACE | 1337 | 80.66 | 99 | 228779946 | 323729 | 8896 | 0.001415 | 0.000039 | 96.52% |
| PART 2 CROWD | 1289 | 106.30 | 180 | 212859262 | 323729 | 8896 | 0.001521 | 0.000042 | 97.35% |
| PART 3 BATTLE | 1397 | 90.76 | 126 | 205075083 | 323746 | 8050 | 0.001579 | 0.000039 | 97.30% |

FIFO batch histogram, all four scenes: about 0.7-0.9% size 32, about 0.6-1.1%
size 64, about 1.2-1.7% size 65-128, 96.5-97.4% size 129-256, and about 0.01%
size 257-512. The default batch size of 256 already covers almost every burst.
Raising the batch size to 512 does not change that distribution in any useful
way. Batch size 512 did need the gather pipe raised from 512 bytes to 1024
bytes, or the emulator run aborted.

Slowmem and interpreter counts are almost the same in every PART run. Most of
those calls happen on the shared boot path, not inside one scene. Of the
slowmem calls, slow writes are the large majority: 321863 writes and 1866
reads on PART 0.

## Hottest blocks

PART 0 FLIGHT:

| Address | Executions | Guest instructions |
|---|---:|---:|
| `0x800057b8` | 26692456 | 55 |
| `0x800057c8` | 26692456 | 51 |
| `0x8000bfa4` | 14916818 | 165 |
| `0x8000be14` | 12932122 | 61 |
| `0x8000bc04` | 12932122 | 193 |

PART 1 RACE: `0x80005478` and `0x80005488`, 24812041 executions each, then
`0x8000b55c` at 19004888.

PART 2 CROWD: `0x80005be4` and `0x80005bf4`, 21578412 executions each, then
`0x8000aee0` at 18713780.

PART 3 BATTLE: `0x80005960` and `0x80005970`, 23910014 executions each, then
`0x8000cae8` at 15626742.

The two hottest blocks in each scene are the same shape. At `0x800057b8` the
guest loads singles, multiplies and adds them, stores singles, and uses
`frsp`. That is a vertex or GX write loop. `0x8000bfa4` is a counted loop
with `lfs`, `fmuls`, `fctiwz`, `stfiwx`, `sthx`, and `frsp`. `0x8000be14` is
a `sthx` / `bdnz` fill loop. `0x8000bc04` does `frsp` and `fdivs` and then
calls out.

## Proposed targets

These are proposals. None of them is implemented in this round.

1. The hottest loops convert and store floats, and they execute `frsp` on
   every iteration. The two hottest PART 0 blocks alone run about 53 million
   times in 900 frames. Safe-fast already keeps FCVT for ordinary values, but
   each conversion still loads FPSCR and tests RN/NI. Dolphin already calls
   `RoundingModeUpdated` when the guest changes that mode. A block-local or
   pinned flag, cleared by that call, would drop the per-conversion FPSCR
   load and test. The common path would stay correct as long as a mode change
   cannot be missed. This is the highest-count guest cost in the profile.

2. Slow writes are about 322000 calls per PART run, against about 220 million
   executed blocks. The fraction is small, but each call leaves the JIT.
   The next step is to classify those writes: gather-pipe, MMIO, or a
   missed fastmem case. If most of them are one repeating address class, a
   fast path for that class is a contained JIT change. Interpreter fallback
   is about 8900 calls, still far below the slow-write count, so it is not
   the first target.

3. Draw calls are about 81 to 106 per field, and CROWD peaks at 180. FIFO
   batching is already delivering 129-256 byte bursts for more than 96% of
   batches, so a larger batch is not the remaining FIFO win. The larger
   graphics cost is the number of draws and the idle wait for the GPU to
   drain. Merging adjacent draws that share state would cut draw calls.
   That is a renderer change and is only a proposal. The idle wait is traced
   in `SYNC.md`. The default-off relax option failed the checksum run and
   stays off.

Raw ARM64 profiles are in `test/emu/matrix/profile-arm64/`. The JIT64
cross-check is in `test/emu/matrix/profile/`. The summarizer is
`test/emu/matrix/summarize_profile.py`.
