# PurMark GameCube: scoring and version notes

Workload and checksum are unchanged. This pack does not edit PurMark sources.

Public tree:
https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/gamecube

Shipped DOL in `GameCube Benchmark.zip`:

- file: `GameCube Benchmark.dol`
- size: 3250688
- SHA-256: `05ded90245b755bd8c8939006019cd8be810ef7d20d903844ae588909741f609`
- on-screen text: `PurMark Emulation Benchmarks: GAMECUBE, VERSION 2`
- expected SAME RUN CHECK: `DF72F8B4`

Scenes: FLIGHT, RACE, CROWD, BATTLE. `-DPART=0..3` repeats one scene.

## Result fields vs the run loop

`source/main.c`:

```c
typedef struct { u32 ticks,pics,secs,sticks,low,check; } Result;
```

The run loop, when a scene ends, writes:

- `q->ticks = ticks - begun`
- `q->check = mixin(...)`
- `q->low` from 30-tick windows

It never writes `pics`, `secs`, or `sticks`. Those stay 0 from the
`*q = (Result){0,0,0,0,999,0}` at `step==1`.

`finish()` scores from `pics` and `secs`:

```c
if (res[i].secs) l += power((float)(int)res[i].pics / (int)res[i].secs / WANTED, 0);
else ok = 0;
...
kept.score = ok ? (u32)(power(l * .25f, 1) * 1000 + .5f) : 0;
```

Because `secs` is always 0, `ok` stays 0 and `kept.score` stays 0. The result
page does not use `kept.score`. It prints GAME FPS from `ticks`
(`STEPS*600/q->ticks`) and FULL SPEED from `total` display pictures.

The runner treats **checksum `DF72F8B4` plus measured wall-clock** as
authoritative. The DOL's internal score is ignored.

## VERSION 2 vs load.h VERSION 3

`main.c` sets `GC_VERSION` to 2, includes `load.h`, then:

```c
#undef VERSION
#undef VERSION_TEXT
#define VERSION 2
#define VERSION_TEXT "VERSION 2"
```

`load.h` still has:

```c
#define VERSION 3
#define VERSION_TEXT "VERSION 3"
```

and comments that HARD 100 is what version 3 shipped with. The DOL that runs
is version 2 on screen. `kept.version = VERSION` is 2. The runner confirms the
DOL by SHA-256 and by the `VERSION 2` string, and records both the header
comment and the on-screen version.

## Possible scoring fix (PurMark only; not done here)

A later PurMark change could:

1. At scene end, set `pics` to pictures actually completed (`STEPS` if the
   scene ran to the end) and `secs` to scene length in console seconds
   (`ticks / ticks_per_second`), so `finish()` has a defined input.
2. Or score from `ticks` the same way the result page already computes GAME
   FPS, and stop reading `pics`/`secs`.
3. Make `load.h` and `main.c` agree on VERSION, or stop including a VERSION
   that `main.c` immediately undefines.
4. Keep the scene workload and SAME RUN CHECK the same if the simulation is
   unchanged. A scoring-only fix should not change `DF72F8B4`. If the check
   moves, that is a new PurMark version.

Until that exists, use an external clock from FLIGHT start to the result page,
and require `DF72F8B4`.
