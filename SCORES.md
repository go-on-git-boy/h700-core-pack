# Scores

Every core gets up to 100 points, three times: **before** (the original core), **after** (with our changes), and **after on the RG35XX SP**
(measured on the handheld). The first two are mostly calculated for the handheld's processor and tested on a computer. 100 would be perfect,
and nearly no core can reach it. Points are only given for what was calculated, measured or tested.

| Core | Before | After | After on the RG35XX SP |
|---|---|---|---|
| [Arduboy, Arduous](cores/arduboy-arduous/README.md) | 33 | **91** | **91** |
| [Neo Geo CD, NeoCD](cores/neo-geo-cd-neocd/README.md) | 78 | **91** | **90** |
| [Dingoo A320, DingooEmu](cores/dingoo-a320-dingooemu/README.md) | 71 | **87** | **88** |
| [PICO-8, FAKE-08](cores/pico8-fake08/README.md) | 38 | **87** | **84** |
| [3DO, Opera](cores/3do-opera/README.md) | 38 | **75** | **84** |
| [Cassette Vision, PD777](cores/cassette-vision-pd777/README.md) | 60 | **83** | **83** |
| [P/ECE, piece-emu](cores/p-ece-piece-emu/README.md) | 34 | **81** | **83** |
| [Uzebox, Uzem](cores/uzebox-uzem/README.md) | 35 | **86** | **80** |
| [MicroW8, uw8](cores/microw8-uw8/README.md) | 65 | **77** | **80** |
| [Apple II, AppleWin](cores/apple2-applewin/README.md) | 72 | **88** | **79** |
| [Commodore 128, VICE x128](cores/c128-vice-x128/README.md) | 66 | **80** | **79** |
| [Commander X16, x16emu](cores/x16-x16emu/README.md) | 36 | **78** | **76** |
| [BBC Micro, b2](cores/bbc-b2/README.md) | 65 | **76** | **74** |
| [Atari Jaguar, Virtual Jaguar](cores/jaguar-virtualjaguar/README.md) | 36 | **73** | **74** |
| [Philips CD-i, CDi 2015](cores/cdi-mame2015/README.md) | 15 | **76** | **72** |
| [NEC PC-FX, Beetle PC-FX](cores/pcfx-beetle/README.md) | 42 | **71** | **69** |
| [Nintendo 64, Mupen64Plus-Next](cores/n64-mupen64plus-next/README.md) | 35 | **74** | **66** |
| [Doom, PrBoom](cores/doom-prboom/README.md) | 31 | **61** | **65** |
| [Quake, TyrQuake](cores/quake-tyrquake/README.md) | 40 | **65** | **62** |
| [PlayStation Portable, PPSSPP](cores/psp-ppsspp/README.md) | not measured | **70** | **59** |
| [Quake II, vitaQuakeII](cores/quake2-vitaquake2/README.md) | 11 | **54** | **53** |
| [Game Boy Advance, gpSP](cores/gba-gpsp/README.md) | 77 | **85** | **not run yet** |
| [Game Boy Advance, mGBA](cores/gba-mgba/README.md) | 84 | **84** | **not run yet** |
| [Super Nintendo, Snes9x](cores/snes-snes9x/README.md) | 82 | **83** | **not run yet** |
| [TIC-80, TIC-80](cores/tic80-tic80/README.md) | 57 | **77** | **not run yet** |
| [Dreamcast, Flycast](cores/dreamcast-flycast/README.md) | not measured | **at least 56** | **at least 56** |

"At least": a part wasn't measured and got no points.

## How the points are given

| Category | Points | All points for | Points lost |
|---|---|---|---|
| **Runs** | 10 | starts in NextUI's own player | 3 if it needs a player that can use the graphics chip, all if it doesn't start in NextUI's own |
| **Faults** | 15 | no known fault | 5 for each one that stops something players use, such as saved states, 2 for each small one |
| **Speed** | 25 | 99 % speed or more | 1 for each per cent below 99 |
| **Stutter** | 15 | at most 25 % of a processor core in the heaviest moment | 1.5 for each 10 % more, and 1 for each per cent that the slowest scene is below 99 % speed |
| **Battery** | 15 | no load at all, so nobody gets quite there | 1 for each 10 % of a processor core on average, all cores together |
| **Accuracy** | 20 | see below | what isn't proven gets no points |

Accuracy: 5 points for the right check number in the whole benchmark, 5 for the same pictures and sound as the original (fewer if they differ),
3 for random programs or other games without a difference, 3 for games played on the handheld by a person, 4 for a check against the real
machine. No core here has the last 4 yet, so none can get more than 96 today.

- **A handheld run counts more than a calculation.** If a core was slower there than calculated, the slower number counts in "before" and "after" too.
- The display shows 59.5 pictures a second, so 99 % is full speed for a game with 60.
- A calculation can't see the graphics chip. It comes out lower than the load on the handheld, so "after" can be higher than "after on the RG35XX SP".
- For 3DO, Jaguar, Apple II, BBC Micro and Arduboy only the highest load was noted on the handheld. It counts as the average for "Battery" too,
  so their real score there is a little higher.
- A new version has to earn the points for being played by a person again. That's why the Super Nintendo and mGBA hardly rise.
- The numbers are for our benchmarks, which are heavy on purpose. They don't say how every game runs.
- "Not measured" means that there is no fair number yet. We don't guess one.

## Points of every core

In this order: before / after / after on the RG35XX SP. "–" is not measured.

| Core | Runs (10) | Faults (15) | Speed (25) | Stutter (15) | Battery (15) | Accuracy (20) | Where points are left |
|---|---|---|---|---|---|---|---|
| Dreamcast, Flycast | – / 7 / 7 | – / 15 / 15 | – / 25 / 25 | – / – / – | – / – / – | – / 9 / 9 | Load on the handheld not measured. Slowest scene 97 %. Same picture as the original not proven. |
| Nintendo 64, Mupen64Plus-Next | 7 / 7 / 7 | 8 / 15 / 15 | 0 / 25 / 25 | 0 / 9 / 7 | 10 / 9 / 3 | 10 / 9 / 9 | Processor use: more than one whole core. Needs our own player for part of the speed. |
| PlayStation Portable, PPSSPP | – / 7 / 7 | – / 15 / 15 | – / 25 / 24 | – / 8 / 3 | – / 6 / 1 | – / 9 / 9 | Processor use, and no room in the heaviest moments (98 % of a core). |
| Super Nintendo, Snes9x | 10 / 10 / – | 15 / 15 / – | 25 / 25 / – | 8 / 10 / – | 8 / 10 / – | 16 / 13 / – | Not run on the handheld yet. |
| Game Boy Advance, gpSP | 10 / 10 / – | 11 / 11 / – | 25 / 25 / – | 6 / 15 / – | 12 / 14 / – | 13 / 10 / – | Four free games crash. Timing a little off, so not every picture is the same. |
| Game Boy Advance, mGBA | 10 / 10 / – | 15 / 15 / – | 25 / 25 / – | 9 / 11 / – | 9 / 10 / – | 16 / 13 / – | Not run on the handheld yet. |
| Neo Geo CD, NeoCD | 10 / 10 / 10 | 15 / 15 / 15 | 25 / 25 / 25 | 6 / 15 / 15 | 9 / 13 / 12 | 13 / 13 / 13 | No other game tried. Saved states not tried on the handheld. |
| 3DO, Opera | 10 / 10 / 10 | 15 / 15 / 15 | 0 / 25 / 25 | 0 / 3 / 11 | 0 / 9 / 10 | 13 / 13 / 13 | Slowest pictures in CROWD. |
| Atari Jaguar, Virtual Jaguar | 10 / 10 / 10 | 13 / 15 / 15 | 0 / 25 / 25 | 0 / 2 / 5 | 0 / 8 / 6 | 13 / 13 / 13 | Processor use and the slowest pictures in FLIGHT and BATTLE. |
| NEC PC-FX, Beetle PC-FX | 10 / 10 / 10 | 8 / 13 / 13 | 11 / 25 / 24 | 0 / 6 / 5 | 3 / 7 / 7 | 10 / 10 / 10 | Processor use. The thin strips in CROWD. |
| Philips CD-i, CDi 2015 | 0 / 10 / 10 | 5 / 10 / 10 | 0 / 25 / 24 | 0 / 11 / 9 | 0 / 10 / 9 | 10 / 10 / 10 | Digital Video discs. No other program tried. |
| Cassette Vision, PD777 | 10 / 10 / 10 | 0 / 10 / 10 | 25 / 25 / 25 | 7 / 15 / 15 | 8 / 13 / 13 | 10 / 10 / 10 | Saved states. No other program tried. |
| Uzebox, Uzem | 10 / 10 / 10 | 15 / 15 / 15 | 0 / 25 / 24 | 0 / 14 / 11 | 0 / 12 / 10 | 10 / 10 / 10 | No other game tried. |
| Arduboy, Arduous | 10 / 10 / 10 | 10 / 15 / 15 | 0 / 25 / 25 | 0 / 15 / 15 | 0 / 13 / 13 | 13 / 13 / 13 | No other game tried. |
| P/ECE, piece-emu | 0 / 10 / 10 | 10 / 10 / 10 | 11 / 25 / 25 | 0 / 14 / 15 | 3 / 12 / 13 | 10 / 10 / 10 | Saved states. No other program tried. |
| Dingoo A320, DingooEmu | 10 / 10 / 10 | 15 / 13 / 13 | 25 / 25 / 25 | 0 / 13 / 14 | 8 / 13 / 13 | 13 / 13 / 13 | The one known difference. No sold game tried. |
| Commander X16, x16emu | 10 / 10 / 10 | 13 / 15 / 15 | 0 / 25 / 24 | 0 / 6 / 6 | 0 / 9 / 8 | 13 / 13 / 13 | Processor use. No other program tried. |
| Commodore 128, VICE x128 | 10 / 10 / 10 | 8 / 13 / 13 | 25 / 25 / 25 | 6 / 11 / 11 | 7 / 11 / 10 | 10 / 10 / 10 | Disks, tapes, cartridges and CP/M not tried. |
| Apple II, AppleWin | 10 / 10 / 10 | 8 / 15 / 15 | 25 / 25 / 24 | 10 / 15 / 10 | 9 / 13 / 10 | 10 / 10 / 10 | No other program tried. |
| BBC Micro, b2 | 10 / 10 / 10 | 10 / 10 / 10 | 25 / 25 / 25 | 4 / 11 / 10 | 6 / 10 / 9 | 10 / 10 / 10 | Saved states. |
| MicroW8, uw8 | 10 / 10 / 10 | 15 / 15 / 15 | 22 / 25 / 25 | 0 / 5 / 8 | 5 / 9 / 9 | 13 / 13 / 13 | Slowest pictures. No other game tried. |
| Doom, PrBoom | 10 / 10 / 10 | 8 / 13 / 13 | 0 / 20 / 20 | 0 / 0 / 1 | 0 / 5 / 8 | 13 / 13 / 13 | Speed: 94 %, although the processor isn't full. |
| Quake, TyrQuake | 0 / 10 / 10 | 10 / 10 / 10 | 16 / 24 / 24 | 0 / 6 / 3 | 4 / 5 / 5 | 10 / 10 / 10 | Saved states. No room in FLIGHT. |
| Quake II, vitaQuakeII | 0 / 10 / 10 | 3 / 5 / 5 | 0 / 22 / 22 | 0 / 4 / 3 | 0 / 5 / 5 | 8 / 8 / 8 | Saved states, Restart, speed (95 %). |
| PICO-8, FAKE-08 | 10 / 10 / 10 | 3 / 13 / 13 | 2 / 25 / 25 | 0 / 14 / 12 | 10 / 12 / 11 | 13 / 13 / 13 | Processor use. Other PICO-8 games not tried. |
| TIC-80, TIC-80 | 10 / 10 / – | 10 / 10 / – | 19 / 25 / – | 0 / 9 / – | 5 / 10 / – | 13 / 13 / – | Saved states. Not run on the handheld yet. |

## Known faults and where the numbers come from

**Dreamcast, Flycast**

- Before: The original was never run with today's benchmark.
- After: handheld run, version 2 (no calculation for this core). Faults: none known.
- After on the RG35XX SP: version 2: 989 of 1000. Faults: none known.

**Nintendo 64, Mupen64Plus-Next**

- Before: handheld run of the easier version 1. Faults: a saved state couldn't be loaded after a fresh start (5); registers not kept when it switches programs (2).
- After: calculated, version 3. Faults: none known.
- After on the RG35XX SP: version 3: 994 and 993 of 1000. Faults: none known.

**PlayStation Portable, PPSSPP**

- Before: The original was only run with the much easier version 1 (995 of 1000), which can't be compared.
- After: calculated, version 2. Faults: none known.
- After on the RG35XX SP: version 2: 983 of 1000. Faults: none known.

**Super Nintendo, Snes9x**

- Before: calculated, version 3. Faults: none known.
- After: calculated, version 3. Faults: none known.
- After on the RG35XX SP: not run yet.

**Game Boy Advance, gpSP**

- Before: calculated, version 2, libretro's build. Faults: Battle Picross crashes (2); three more free games crash (2).
- After: calculated, version 2. Faults: Factory Bots crashes (2); three more free games crash (2).
- After on the RG35XX SP: not run yet.

**Game Boy Advance, mGBA**

- Before: calculated, version 3. Faults: none known.
- After: calculated, version 3. Faults: none known.
- After on the RG35XX SP: not run yet.

**Neo Geo CD, NeoCD**

- Before: calculated, version 2. Faults: none known.
- After: calculated, version 2. Faults: none known.
- After on the RG35XX SP: version 2: 42.4 s instead of 42.3. Faults: none known.

**3DO, Opera**

- Before: calculated, version 1. Faults: none known.
- After: calculated, version 1. Faults: none known.
- After on the RG35XX SP: version 1: 42.4 s instead of 42. Faults: none known.

**Atari Jaguar, Virtual Jaguar**

- Before: calculated, version 2. Faults: black strip at the right, ragged edge (2).
- After: calculated, version 2. Faults: none known.
- After on the RG35XX SP: version 2: 42.4 s instead of 42. Faults: none known.

**NEC PC-FX, Beetle PC-FX**

- Before: calculated, version 2. Faults: crashes without pcfx.rom (5); characters wrong after a reset (2).
- After: calculated, version 2. Faults: thin strips in some figures of CROWD, cause open (2).
- After on the RG35XX SP: version 2: 42.7 s instead of 42. Faults: thin strips in some figures of CROWD, cause open (2).

**Philips CD-i, CDi 2015**

- Before: calculated, version 1. Faults: a saved state could end the core (5); Digital Video discs don't work (5).
- After: calculated, version 1. Faults: Digital Video discs don't work (5).
- After on the RG35XX SP: version 1: 46.7 s instead of 45.7. Faults: Digital Video discs don't work (5).

**Cassette Vision, PD777**

- Before: calculated, version 1. Faults: runs about four times too fast (5); no sound in some players (5); buttons not asked for (5); no saved states (5).
- After: calculated, version 1. Faults: no saved states (5).
- After on the RG35XX SP: version 1: 42.5 s instead of 42. Faults: no saved states (5).

**Uzebox, Uzem**

- Before: calculated, version 1. Faults: none known.
- After: calculated, version 1. Faults: none known.
- After on the RG35XX SP: version 1: 42.7 s instead of 42. Faults: none known.

**Arduboy, Arduous**

- Before: calculated, version 1. Faults: only half of the sound is sent (5).
- After: calculated, version 1. Faults: none known.
- After on the RG35XX SP: version 1: 59.5 pictures a second. Faults: none known.

**P/ECE, piece-emu**

- Before: calculated, version 2. Faults: no saved states (5).
- After: calculated, version 2. Faults: no saved states (5).
- After on the RG35XX SP: version 2: 42.3 s instead of 42. Faults: no saved states (5).

**Dingoo A320, DingooEmu**

- Before: calculated, easier version 1, two scenes. Faults: none known.
- After: calculated, version 2. Faults: a faulty program isn't always stopped with an error (2).
- After on the RG35XX SP: version 2: 42.3 s instead of 42. Faults: a faulty program isn't always stopped with an error (2).

**Commander X16, x16emu**

- Before: calculated, version 1. Faults: random points in sprites at the end of the video memory (2).
- After: calculated, version 1. Faults: none known.
- After on the RG35XX SP: version 1: 42.9 s instead of 42. Faults: none known.

**Commodore 128, VICE x128**

- Before: calculated, version 1. Faults: Restart ends in garbled letters (5); noise of the newer sound chip starts at random (2).
- After: calculated, version 2. Faults: old lines in the first 80 column picture (2).
- After on the RG35XX SP: version 2: 42.4 s instead of 42. Faults: old lines in the first 80 column picture (2).

**Apple II, AppleWin**

- Before: calculated, version 2. Faults: crashes when it is closed (5); 120 useless log lines a second (2).
- After: calculated, version 2. Faults: none known.
- After on the RG35XX SP: version 2: 42.9 s instead of 42. Faults: none known.

**BBC Micro, b2**

- Before: calculated, version 2. Faults: saved states don't work (5).
- After: calculated, version 2. Faults: no saved states (5).
- After on the RG35XX SP: version 2: 100 % speed. Faults: no saved states (5).

**MicroW8, uw8**

- Before: calculated, easier version 1, two places. Faults: none known.
- After: calculated, version 2. Faults: none known.
- After on the RG35XX SP: version 2: 42.2 s instead of 42. Faults: none known.

**Doom, PrBoom**

- Before: calculated, version 2, FLIGHT and RACE; speed from the handheld. Faults: saved states lose the place after the game was closed (5); sky missing in sky boxes with several threads (2).
- After: calculated, version 2, FLIGHT and RACE; speed from the handheld. Faults: a far wall can be black for a moment after loading (2).
- After on the RG35XX SP: version 2: 48.1 s instead of 45.3. Faults: a far wall can be black for a moment after loading (2).

**Quake, TyrQuake**

- Before: calculated, version 1, FLIGHT and RACE. Faults: no saved states (5).
- After: calculated, version 1, FLIGHT and RACE. Faults: no saved states (5).
- After on the RG35XX SP: version 1: 42.7 s instead of 42. Faults: no saved states (5).

**Quake II, vitaQuakeII**

- Before: calculated, version 1, FLIGHT and RACE. Faults: no saved states (5); Restart does nothing (5); starts with a picture far too large for this screen (2).
- After: calculated, version 1, FLIGHT and a later scene; speed from the handheld. Faults: no saved states (5); Restart does nothing (5).
- After on the RG35XX SP: version 1: 44.0 s instead of 42. Faults: no saved states (5); Restart does nothing (5).

**PICO-8, FAKE-08**

- Before: calculated, version 2; speed from the handheld. Faults: saved states hold no game (5); Restart ends on the start page (5); cos can be wrong (2).
- After: calculated, version 2. Faults: a game over 2 MB can't be saved (2).
- After on the RG35XX SP: version 2: 42.2 s instead of 42. Faults: a game over 2 MB can't be saved (2).

**TIC-80, TIC-80**

- Before: calculated, version 2. Faults: saved states don't bring the game back (5).
- After: calculated, version 2. Faults: saved states don't bring the game back (5).
- After on the RG35XX SP: not run yet.

The numbers are in [docs/scores.json](docs/scores.json), and [scripts/grade.py](scripts/grade.py) works out the points. State: 2026-12-25.
