# Notes for core builders: what version 4 of the GameCube core taught us

**These notes are from version 4, written before it had run on the handheld.** Each number says where it comes from:

- **RG**: measured on the handheld
- **PC**: measured on an x86 computer
- **EMU**: the ARM file in QEMU on a computer. Shares of work only. A Cortex-A53 weighs instructions differently, so don't read these as speed.

## Where it started

Version 3 runs our GameCube benchmark at about 43 % speed (RG). Its game thread takes 85 to 89 % of one core (RG), and half the resolution brings no speed (RG). So more work on pixels is useless there, and the game thread is what counts.

## Which thread does what

| Thread | Work | Core |
|---|---|---|
| CPU thread | the game's translated code, timers, hardware registers, the sound chip's program | free, or core 3 with `dolphin_thread_places` = `game` or `all` |
| main thread (the player's) | reads drawing commands, loads vertices, calls the graphics driver | free, cores 0 to 2 with `game`, core 2 with `all` |
| Sound thread, new | mixes, stretches, hands sound to the player | free, cores 0 and 1 with `game` or `all` |

The game's own code can't be split: it is one line of steps that build on each other. Only the work around it can move. In version 3 the game thread's time went like this (EMU, scene FLIGHT, waiting left out): about 70 % translated game code, 20 % handing over drawing commands, 8 % mixing sound.

## Number conversion: how it was found and cut

- **Found** by sampling the program counter of the game thread every millisecond. The JIT's code shows up as one unnamed block, so it needs the JIT's own list of blocks (Dolphin writes one if `PERF_BUILDID_DIR` is set) and a copy of the code memory. Then each sample can be put on an ARM instruction.
- **What it was:** 25 to 35 % of the samples in translated code were in one helper (`cdts`). PowerPC keeps every float as a double. Storing a single then needs a conversion that keeps every bit, even of special numbers, and the JIT only knows within one block that a value already is a single. So each value that crossed a block border took the slow way. Loading had a test and a branch per value, and multiplications had an extra rounding step.
- **Cut** by using one `FCVT` instruction and leaving out the test and the rounding. The result only differs for NaNs, for denormals when the game has them switched off, and for doubles that were never rounded to singles. That can matter to a game, so there is a switch (`dolphin_fast_float_moves`).

## Drawing commands in batches

The console sends commands in pieces of 32 bytes. Dolphin did a copy, two atomic additions, a status check and a wake-up for each. Now up to 256 bytes wait on the game thread's side, and the drawing thread takes up to 2048 at once (`dolphin_fifo_batches`). What waits is sent early at every timer step and before the game looks at a register that would show it. If the game has set a breakpoint in the buffer, the drawing thread goes back to 32 bytes.

**Fault found and fixed (2026-12-29):** when a program resets the gather pipe (libogc does in `GX_RestoreWriteGatherPipe`), Dolphin threw away everything still waiting, which with batches could be up to 224 bytes the console would already have written. A test program writing 4 to 500 words through a redirected pipe got 0, 0, 0, 0, 64, 64, 192 and 448 of them; with the fix, or with batches off, all of them. Display lists made with `GX_BeginDispList` were right either way. Builds made before the fix (including handheld test version 4) need `dolphin_fifo_batches=disabled` to be safe.

## Sound thread

`Source/Core/DolphinLibretro/SoundThread.cpp` in the patch.

- **Why the sound broke up:** the core gave the player the sound of one game picture per game picture. At 41 % speed that is 41 % of what the speaker needs. The rest was silence.
- The game thread now only says how many samples it has made. The sound thread mixes them and calls the player in real time, paced by the clock and by what the player says about its buffer.
- If too few samples come in, it stretches them (WSOLA): pieces of 2048 samples that overlap by half, each moved by up to 512 samples to where it fits best to the one before. So the pitch stays, and the music slows down with the game.
- At full speed the samples pass through unchanged. Then the game thread waits once 45 ms are queued, which keeps the game at the right speed, as the player's full buffer did before.
- If the game stops for about 0.3 s, the sound fades out.

## What helped and what didn't

| Change | Result | Where |
|---|---|---|
| Fast number conversion, and skipping sound sources that are silent | game thread 22 % less work | EMU |
| That plus batches and the sound thread | game thread 43 % less work | EMU |
| Batches, mixing skipped, without the number change (ARM only), with a game thread slowed down on purpose | 900 pictures in 26.0 s instead of 35.2 | PC |
| Batches alone, same test | 26.0 s instead of 34.2 | PC |
| Sound at 41 % speed | no gaps in 35 s, before 823 gaps, 57 % silent. Pitch unchanged | PC |
| Threads kept on their cores | 22.5 to 22.8 s instead of 24.9, one run each | PC |
| Half the resolution (version 3) | no gain | RG |
| Letting the game start the next picture while the last one is still drawn | never faster, taken out | PC |
| A driver thread (`mesa_glthread`) | doesn't start. By its source, Mesa 26.2.4's Panfrost driver doesn't offer what it needs | source and PC |
| Speed of version 4 | not measured | |

The pictures are the same: 74 of 74 against version 3 with the right check number `DF72F8B4` (PC, where the number change isn't active). The ARM file ran to the end too, with the same check line. With and without the number change, 71 of 73 pictures are identical, and 14 pixels differ by one step in the other two (EMU).

## What could carry over to the Nintendo 64 core

This is a judgement, not a test. We haven't profiled the Nintendo 64 core.

**Likely:**

- The way of looking. Sample the thread that is the limit, and look inside the JIT's code. Helpers for exact special cases, called for every value, are easy to miss.
- The sound thread, for any core that hands over sound once per picture. It only needs "this many samples were made" and a function that gives them. It repairs the sound at low speed, and adds speed only if mixing takes real time on the game thread.
- Keeping the game thread on one core. Cheap to try, but unmeasured on the handheld.
- Batches, wherever two threads exchange many small pieces with an atomic operation or a wake-up for each. If the Nintendo 64 core draws on a second thread, look at how many commands go over per wake-up.
- What didn't work: the driver thread can't help any OpenGL core here, since it is the same driver.

**Only GameCube (and Wii):**

- The number conversion itself. It comes from PowerPC keeping singles as doubles. The Nintendo 64's processor keeps singles as singles, so this cost shouldn't exist there. Its exact rounding modes and comparisons might be a similar case, and worth a look in the profile.
- The 32-byte pieces of the command buffer and the registers around it.

## Test: the game runs on while a picture is shown (after version 4)

**Off by default. Not run on a handheld yet.**

In dual core the libretro core stops the game thread at the end of every field until the player calls `retro_run` again. With `dolphin_run_ahead` it goes on with the next field and only waits if the player hasn't come back for the one before. When the game is idle and the drawing loop isn't running, it waits for the loop, so no drawing is skipped. Save states, loading, reset and closing first go back to the stopped state.

`dolphin_wait_log` writes a line to stderr every 150 pictures (`H700 waits:`) with the share of time the game thread is busy, stopped at a field's end and waiting for drawing.

On a PC (Mesa software driver, PurMark version 2): check number `DF72F8B4` both ways. With run ahead, every picture shown also appears in a one-core run, and about 1 % of that run's pictures are not shown. Without it, the game's own count was 47 to 60 pictures a second in two runs and many pictures differ from the one-core run; with it, 60 in two runs. Save, load and closing work.

## Skipping the wait for drawing (test, off)

**Off by default. Not run on a handheld yet. It shows picture faults on a PC.**

`dolphin_skip_draw_wait` finds libogc's `GX_DrawDone` in memory (homebrew only; Nintendo's library has other code) and makes its wait test always pass, so the game thread doesn't stop until the drawing is finished. Last night's handheld runs had the game thread waiting for drawing 12 to 14 % of the time, which is the most this can give back.

PC, PurMark version 2: check number `DF72F8B4`. In the first 40 seconds an older picture came back after a newer one 22 times with the option and never without it (5 times in the first 3,900 pictures of a second, full run).

## Reordering the translated code (test, off)
`dolphin_reorder_code` (ARM only) puts each translated block's finished ARM code in an order the two-wide, in-order Cortex-A53 waits less on. Memory accesses keep their order; jumps, system instructions, block-link sites and fast memory accesses that may be patched later don't move.

In our processor model (not on the handheld) PurMark's game thread needs 11 % less work a picture. All 545 test pictures are identical with it on and off; 18 other free libogc examples that draw the same each run, a self-rewriting code test and save then load are identical too. A random instruction test (80,000 reordered runs) found one mistake, now fixed. LLVM's Cortex-A53 timings give the same saving as our model on the translated code. The longest single picture in the model's run got longer (cause not known). Not run on the handheld, and not tried with bought games.

## Translating a whole loop as one piece (test, off)
`dolphin_translate_loops` (ARM only) is a small second translator for loops made of common instructions (single loads and stores, simple integer and single-precision arithmetic, compares, jumps). It keeps the loop's registers in host registers across its jumps and goes back to Dolphin's own code for anything else: a value that is not a normal single, an address outside main memory or the gather pipe, the FPU or flush-to-zero off, an interrupt, a changed instruction.

In our processor model (not on the handheld) one of PurMark's vertex loops takes 134 to 152 cycles a vertex, against 220 from Dolphin with reordering and about 97 written by hand. On the final build: 300 random loops give the same results with it on and off (one mistake with denormals found and fixed; two earlier runs showed one or two differing loops that 16 later runs did not repeat, cause not found); a rewritten loop, save then load, PurMark's pictures and memory, and 19 free programs are identical. Not run on the handheld, not tried with bought games, not tried together with the PurMark split.

## Lowering the console's clock only when slow (test, off)

Dolphin's "CPU Clock Rate" makes the emulated processor slower while video and sound timing stay as they are. A game that keeps time then drops pictures instead of running slowly. `dolphin_auto_cpu_clock` does it only when needed: once a second, too slow means one step down (to 60 % at most), and after some good seconds one step up is tried.

Tested on a computer only. A program of our own with light and heavy scenes, clock fixed at 70 %: light scenes kept every picture, heavy ones every other one, and game time was unchanged. A game that moves by counting pictures moves slower for every picture dropped. In a computer model of PurMark (calculated), 70 % halves the game thread's work per screen refresh and about 273 of 500 refreshes get a new picture. The automatic version was tried with a made-up device that keeps full speed only up to a given clock (test build only): it stepped down to that clock, tried one step up with doubling waits, and went back to 100 % once the device was fast. With PurMark at 70 % fixed, the pictures looked right and the sound matched full clock (0.996 loudness match after lining up the start, no gaps), while the animation advanced by pictures and so fell behind.


## Not reading the empty screen copy back (test, off)

With "XFB to texture only" (the default) the memory of each screen copy is filled with a fixed pattern, and Dolphin then reads all of it back to work out its check value, once after the copy and again when the picture is shown. On the handheld texture check values were 13 % of the drawing thread's processor time, and on a computer PurMark showed two full 614 KB reads per screen copy. `dolphin_known_copy_hash` works out the first check value once for each size and reuses it. The read when the picture is shown stays, so memory written by the game is still noticed.

Checked on a computer: the reads per screen copy fell from two to one, and PurMark's pictures with it on differ from off no more than two runs with it off differ from each other. The gain on the handheld is not measured.

## Building with a recorded profile (test)

The core can be built with link-time optimization and a profile: `-DENABLE_LTO=ON`, first with `-fprofile-generate=DIR`, run some free programs and PurMark, then rebuild the same folder with `-fprofile-use=DIR -fprofile-partial-training -fprofile-correction`. The test host must call `__gcov_exit` before it ends, or nothing is saved. In our processor model (calculated, PurMark, which was also in the profile) the drawing thread needed 12 % fewer cycles and the game thread 1 % fewer, because the game thread mostly runs translated code. Not measured on the handheld.
