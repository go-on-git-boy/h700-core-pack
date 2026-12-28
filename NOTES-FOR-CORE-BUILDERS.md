
## Test: our own memory copy and fill for GameCube games

Option `dolphin_fast_routines` (off by default, needs a restart of the game). About 90 pictures in, the core
looks for `memcpy` and `memset` (names from Dolphin's signature database, plus fingerprints of the libogc builds).
Each one is replaced only if the game's own code, run in the interpreter on test data, gives the same memory and
return value as ours. Overlapping copies and addresses outside main memory still run the game's own code.
The replaced routine is charged the console time the original took in the test. Registers that a caller may not
rely on are left as they were, unlike the original.

Estimated on the virtual RG35XX SP (not the handheld), busiest thread: a test program doing 4 KB copies and fills
45 % to 36 % (idle 35 %); 16 to 48 byte ones 41 % to 41 %; PurMark 96 % to 96 %. No bought game was tried.

A matrix product (`PSMTXConcat`) was tried and taken out: ours was slower than the translated original
(39 % to 50 %). libogc builds of it can also read their 0/1 constant from a wrong address (a 12-bit offset is
cut off), so their results depend on whatever lies there.
