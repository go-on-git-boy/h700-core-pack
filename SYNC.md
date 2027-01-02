# Draw-wait sync

This note traces the wait that the H700 log calls "waiting for drawing".
It is not a handheld measurement. The percentages quoted below are from the
user's earlier device log and are repeated only as the question being traced.

`skip_draw_wait` stays off. It patches the game's own draw-done spin and
earlier tests saw stale or out-of-order frames.

## What the log counts

`Libretro::LogWaits` in `Source/Core/DolphinLibretro/Main.cpp` prints three
game-thread shares:

- busy: thread CPU time
- stopped at field end: `H700::g_cpu_paused`
- waiting for drawing: `H700::g_cpu_drawing`

`g_cpu_drawing` is incremented in only one place: `FifoManager::FlushGpu`
in `Source/Core/VideoCommon/Fifo.cpp`. `FlushGpu` returns immediately in
single-core mode and on the deterministic GPU thread. In the shipped
dual-core libretro path it:

1. If run-ahead is on, spins while the GPU loop is stopped and the FIFO
   still has bytes, unless a breakpoint or a CP interrupt is waiting.
2. Calls `m_gpu_mainloop.Wait()`, which blocks until the GPU thread has
   drained the work it was given.

So the logged "waiting for drawing" time is time spent inside `FlushGpu`.
It is not the game's own GX draw-done spin. That spin is guest code and
shows up as busy time.

## Who calls FlushGpu

| Caller | When | Counted as waiting for drawing |
|---|---|---|
| `CoreTimingManager::Idle` | `SyncOnSkipIdle` is true, which is the default. The idle loop waits until the FIFO is finished so VI does not run ahead of the GPU. | yes |
| `CommandProcessorManager::GatherPipeBursted` | Unlinked FIFO, dual core, and the previous FIFO still has data. | yes |
| `FifoManager::ExitGpuLoop` | Shutdown. | yes |
| `H700Routines::Look` | Once, before the fast-routine signature scan. | yes |

Other waits exist and are not this counter:

- Field end, with run-ahead on: `Core::HandOverField` waits until the
  frontend has taken the previous field. That time is `g_cpu_paused`,
  logged as "stopped at field end".
- Field end, with run-ahead off: the libretro path stops the GPU loop at
  the field boundary. The frontend then presents. The game thread is not
  inside `FlushGpu` for that handoff.
- BP/PE token, draw-done, and EFB peek: the guest reads CP or PE registers.
  `SyncGPUForRegisterAccess` calls `SyncGPU`, and `SyncGPU` waits only when
  the deterministic GPU thread is enabled. The shipped dual-core path does
  not take that wait. The guest spin itself is busy time.
- FIFO high watermark: the CP raises an interrupt. The CPU handles it.
  `GatherPipeBursted` wakes the GPU with `RunGpu` and does not call
  `FlushGpu` on the linked path.
- XFB swap: `VideoBackendBase::Video_OutputXFB` calls `SyncGPU(Swap)` only
  for the deterministic GPU thread. The dual-core path queues the swap.

The device log's 12-17% "waiting for drawing" is therefore the idle
`FlushGpu`, plus any unlinked-FIFO flush. PurMark and the games in that
log use the linked FIFO, so the idle path is the one that matters.

## Run-ahead and FIFO batching

Run-ahead 1 does not remove the idle `FlushGpu`. It adds a separate
field-end wait, and `FlushGpu` itself may spin while the GPU loop is
paused for the frontend. The device log already had run-ahead at 1, so
that wait is already in the measured mix. Turning run-ahead off would
move the field handoff, not the idle flush.

FIFO batching changes how many gather-pipe bytes are handed over at once
(32 versus up to 256 by default). It changes burst size and how often
`RunGpu` is called. It does not change `CoreTimingManager::Idle`, which
still calls `FlushGpu` on every idle when the relax option is off.

## Safe ways to reduce the wait

These keep the game's draw-done wait intact. None of them is
`skip_draw_wait`.

1. Larger host FIFO buffers. The video buffer is already 2 MiB
   (`FifoManager::FIFO_SIZE`). Growing it helps only the rare wraparound
   path. It does not shorten an idle `FlushGpu`.
2. Watermark tuning. The high watermark is written by the guest. Lowering
   it in the emulator would change when the game sees a CP interrupt.
   That is not safe as a default.
3. Dual-core consume size. `PNGC_FIFO_CONSUME_SIZE` already caps how much
   the GPU thread takes at once, default 2048. A smaller consume size
   makes the GPU yield sooner. It does not remove the idle wait for the
   FIFO to empty.
4. Defer the idle flush until the FIFO is actually behind. This is the
   change that matches the logged wait. It is implemented only behind
   `dolphin_relax_idle_draw_wait` / `PNGC_RELAX_IDLE_DRAW_WAIT`, default
   off.

## Relax idle draw wait

Default: off.

When the option is on, `CoreTimingManager::Idle` still wakes the GPU.
It calls `FlushGpu` only if the FIFO distance is above `CPHiWatermark`
or a CP interrupt is waiting. Otherwise it calls `RunGpu` and returns
without waiting for the FIFO to drain.

Counters, written to `pngc-opt.json`:

- `idle_draw_waits`: idle calls that still waited
- `idle_draw_skips`: idle calls that only woke the GPU

The option does not patch guest code, does not skip the draw-done spin,
and does not change swap or EFB reads. The risk is the one the idle
comment already names: if the CPU advances VI while the GPU is still
behind, a frame can be late. Leave the option off.

A native x86_64 GLES run of PurMark with this option on did not write
SAME RUN CHECK. It ran 4000 frames, matched 1.7% of the baseline frame
hashes, and recorded `idle_draw_waits=0` and `idle_draw_skips=16324009`.
The idle path never waited, and the guest checksum never finished. That
is an emulator result, not a handheld result. The option stays off.
