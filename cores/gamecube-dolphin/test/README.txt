GAMECUBE CORE, VERSION 4 (for one run on the RG35XX SP)

Not tested on the handheld yet. Every gain below was counted or timed on a computer. It is not a measured speed.

WHAT IS IN HERE
  dolphin_libretro.so   the new core, 64-bit ARM, same compiler as version 3
  h700.patch            all changes as source, against Dolphin's libretro version (commit 28d9a231)
  since-version-3.patch only what is new since version 3
  build.sh              builds the core from the original source and h700.patch
  LICENSE, THIRD-PARTY-LICENSES.txt   GPL-2.0-or-later, and the parts by others
  SHA256SUMS            check sums

HOW TO INSTALL
  1. Keep the core that is there: rename Roms/.card2/.emulators/cores/dolphin_libretro.so
     to dolphin_libretro.v3.so.
  2. Copy the new dolphin_libretro.so into the same folder. Nothing else changes.
  3. To go back, delete the new one and rename the old one back.

WHAT WAS FOUND
  Version 3 is held back by the thread that runs the game (85 to 89 % of one core). In our benchmark
  this thread spent about 70 % on the game's own code, 20 % on handing drawing commands to the
  drawing thread and 8 % on mixing sound (ARM file in an emulator on a computer, FLIGHT).
  - The game's own code is one line of steps that build on each other. It can't be split over cores.
    But a good part of it was exact conversion of numbers that didn't need it.
  - The other two parts can be made smaller or moved.

WHAT CHANGED SINCE VERSION 3, each with its own switch
  Same picture, on by default:
  - dolphin_fast_float_moves = enabled
    Numbers go between single and double precision with one instruction instead of a call. With the silent
    sound sources skipped, the game thread does 22 % less work in the emulator. Special numbers can lose bits, so if a real game breaks, turn it off first.
  - dolphin_fifo_batches = enabled
    Drawing commands go to the drawing thread up to 256 bytes at a time instead of 32, and it reads up to
    2048 at a time. Less work for both threads.
  - dolphin_sound_thread = enabled
    Sound is mixed on a thread of its own, and stretched when the core is slow (see SOUND).
  All three: the game thread does 43 % less work in the emulator.
  Off by default, to be tried:
  - dolphin_thread_places = game
    The game thread stays on core 3, and the drawing thread keeps off it.
  - dolphin_thread_places = all
    The game thread stays on core 3 and the drawing thread on core 2.

THE RUN: ONE CHANGE AT A TIME
  Game: GameCube Benchmark with PurMark version 2. Set options in the pak's default.cfg (or minarch.cfg),
  then start fresh. Version 3 took 24.4 s for FLIGHT, 24.3 RACE, 21.9 CROWD, 24.2 BATTLE. Full speed is 10.5 s each.

  Run  Options                                        Why
  A    none (new core as it is)                       the gain of all parts together
  B    dolphin_thread_places = game                   does a fixed core help?
  C    dolphin_thread_places = all                    only if B is faster than A
  The next three show what each part brings. FLIGHT is enough. Skip them if A is no faster than version 3.
  D    dolphin_fast_float_moves = disabled
  E    dolphin_fifo_batches = disabled
  F    dolphin_sound_thread = disabled                also shows the old sound for comparison

  Write down for each run: seconds per scene, load of each thread and core, load of the graphics chip,
  temperature at the start and the end, and the check number.
  - The check number must be DF72F8B4 in every run.
  - Listen to A: does the sound hold together, and is it all right that the music plays slower?
  - Heat: the same benchmark now needs less work, but it is done in less time, so the load per second can
    go up. Stop at 65 C as before, with the charger out. The speed that counts is the one it holds while warm,
    so if A is clearly faster, let it run twice in a row and compare the second time.

SOUND
  Why it broke up: the core handed over the sound of one game picture per game picture. At 41 % speed that is
  41 % of the sound that the speaker needs, and silence filled the rest.
  Now the sound is stretched to fill the time. Recorded on a computer with the core held at 41 % speed:
    version 3   823 gaps in 35 s, silent for 57 % of the time
    version 4   no gap
  - The pitch stays the same (measured: 0 cents off). The music plays slower, in step with the game.
  - The sound comes a little later than before: about 45 ms at full speed, about 150 ms at 41 %.
  - Very slow music can sound a bit rough, and drum hits can double.
  - At full speed the samples pass through unchanged.
  - Fast forward beyond full speed works only if the player tells the core about it.

TESTED ON A COMPUTER
  - Whole benchmark with the core built for the computer: right check number, with one and with two threads,
    and 74 of 74 pictures identical to version 3.
  - Whole benchmark with the ARM file in an emulator: the check line on the last picture matches the computer's.
    With and without fast_float_moves, 71 of 73 pictures are identical. In the other two, 14 pixels differ by one step.
    That was at a quarter of the resolution with rough pixel math, to save time.
  - The file in this package differs from that one only in how the sound is paced. It was started in the emulator
    with everything on: 13 of 13 pictures the same.
  - With a game thread slowed down on purpose, the computer needed 26.0 s instead of 35.2 for the same pictures.
    The number change isn't in that, because it only exists for ARM.

TRIED AND LEFT OUT
  - Letting the game work one picture ahead of the drawing thread. It worked, but was never faster.
  - A thread of its own for the graphics driver. The driver for this chip doesn't support it.

WHAT IS UNKNOWN
  - The speed on the handheld.
  - Real games. Only the benchmark was tried. A game with much 3D code should gain like the benchmark.
