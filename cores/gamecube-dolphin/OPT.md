# PNGC optimization switches

Every item stays independently switchable. Nothing here turns a test option on
by default. Device results are not claimed.

| Item | Switch | Shipped default | Notes |
|---|---|---|---|
| 1 reorder | `dolphin_reorder_code`, `PNGC_REORDER_CODE`, `PNGC_REORDER_VERIFY` | off | Memory order, barriers, branches, and side effects stay pinned. A failed safeguard restores the original code. |
| 2 thread places | `dolphin_thread_places`, `PNGC_THREAD_PLACES` | disabled | Modes: disabled, game, all, cpu3, split, audio0. Failed `sched_setaffinity` is logged and ignored. |
| 3 PGO | `PNGC_PGO=generate\|use` | existing profile remains the download recipe | Fresh generate/use path. Existing `gcda-clean.tar.gz` and non-PGO stay comparison targets. |
| 4 known copy | `dolphin_known_copy_hash`, `PNGC_KNOWN_COPY_HASH`, `PNGC_KNOWN_COPY_VERIFY` | off | Verify rehashes every 30th skip and counts mismatches. |
| 5 fast routines | `dolphin_fast_routines`, `PNGC_FAST_ROUTINES` | off | Replacement still requires the interpreter test against the game's own code. |
| 6 translate loops | `dolphin_translate_loops`, `PNGC_TRANSLATE_LOOPS`, `PNGC_TRANSLATE_LOOPS_VERIFY` | off | Verify samples every 64th execution (`PNGC_TRANSLATE_LOOPS_VERIFY_EVERY`). It replays the interpreter from the loop entry, compares GPRs, FPRs, CR, XER, FPSCR, MEM1, the gather pipe, and FIFO bytes, counts a mismatch, and disables that loop. A replay that does not reach the exit PC is logged and does not disable the loop. |
| 7 fast float | `dolphin_fast_float_moves`, `PNGC_FAST_FLOAT_MOVES` | on, meaning safe-fast | `enabled` and `safe-fast` keep FCVT for ordinary values. The accurate conversion is used for a signaling NaN, a denormal, a double below the single normal range (biased exponent 1..896), and any FPSCR rounding mode other than round-to-nearest or NI set. The common double-to-single path executes 10 instructions, 9 more than the unchecked FCVT. Conditional branches cannot span the gap between near and far code, so each far exit is an unconditional branch that the common path skips. `fast-unsafe` is the old unchecked path. `disabled` is the accurate path. The qemu-aarch64 harness reports 62 divergences in 264 cases for fast-unsafe and 0 for safe-fast. Store-safe conversions still use the unchecked instruction, as before. This is an emulator result, not a handheld result. |
| 8 FIFO batches | `dolphin_fifo_batches`, `PNGC_FIFO_BATCHES`, `PNGC_FIFO_BATCH_SIZE`, `PNGC_FIFO_INTEGRITY` | on, 256 bytes | WPAR path still sends waiting bytes before `ResetGatherPipe`. Batch size 512 needs the 1024-byte gather pipe. A 512-byte pipe overflowed and aborted the emulator run. |
| 9 run ahead | `dolphin_run_ahead`, `PNGC_RUN_AHEAD` | off | Runner records the input-to-present frame proxy separately from throughput. |
| 10 graphics profile | `dolphin_bench=deep` | off | Stage timers only. No renderer rewrite. |
| 11 skip draw wait | `dolphin_skip_draw_wait`, `PNGC_SKIP_DRAW_WAIT` | off | Warning: earlier tests saw stale or out-of-order frames. |
| 12 renderer | none | unchanged | No renderer rewrite. |
| 13 relax idle draw wait | `dolphin_relax_idle_draw_wait`, `PNGC_RELAX_IDLE_DRAW_WAIT` | off | Idle waits for the drawing thread only when the FIFO is above the high watermark or a CP interrupt is waiting. Counters: `idle_draw_waits`, `idle_draw_skips`. See `SYNC.md`. |

Overrides: env wins over `pngc-override.cfg` (`PNGC_OVERRIDE_FILE`). The file
wins over the frontend. That is how NextUI minarch and the GLES host set
options without RetroArch `--appendconfig`.

Handheld reference, from the installed PNGC core's `NGC.txt` and not from PurMark:
40.0–43.7 pictures/s, run ahead already 1, game thread busy 84–89% with
12–17% waiting for drawing, main thread about 60% busy with about 80% in the
drawing loop. The game thread waits on the draw thread, so thread places,
FIFO batch size, and run-ahead stay separate opt-matrix rows.

Gather-pipe reset: `Interpreter_SystemRegisters.cpp` `SPR_WPAR` still calls
`SendWaiting()` before `ResetGatherPipe()`. That write changes the gather-pipe
address, so bytes already written must reach the old FIFO first.

`PI_FIFO_RESET` / `GXAbortFrame` is different. The pinned tree and current
upstream Dolphin `ProcessorInterface.cpp` both call `ResetGatherPipe()` and
then `ResetFifo()` with no `SendWaiting()`. `GXAbortFrame` means the frame is
abandoned. Flushing the gather pipe first would hand those commands to the
FIFO, and in dual-core mode the GPU thread could consume them before
`ResetFifo()` runs. Hardware abort drops the unfinished frame, including
bytes that have not left the gather pipe. Copying the WPAR flush onto this
path would be the bug. The abort path is unchanged.
