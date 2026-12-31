# Apple II: AppleWin, PurCore build (PA2)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[AppleWin](https://github.com/audetto/AppleWin) by the AppleWin team and audetto, at commit
`21727fe017b629d21245af9ac150ab233c97b133`, plus [h700.patch](h700.patch).

**There is no finished core to download.** The original source and every finished core of it contain system programs that belong to Apple. So we publish only our changes. If you build the core, the result contains those programs and may not be passed on.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 98 % speed in version 2 of our benchmark, 99 % in the easier version 1.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 72 | **88** | **79** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 8 | 15 | 15 |
| Speed, up to 25 | 25 | 25 | 24 |
| Stutter, up to 15 | 10 | 15 | 10 |
| Battery, up to 15 | 9 | 13 | 10 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: No other program tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

[Apple II Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/apple2), version 2, on the handheld: **98 % speed** (42.9 seconds instead of 42), with at most 48 % of one processor core, and the right check number (`46D6DE63`). That was our own earlier build of exactly this patch.

Version 1 of the benchmark, which is easier, with the version before this one: **99 % speed**, with 53 to 55 % of one processor core (`B87920E0`).

| Scene | Pictures a second in the computer's own time |
|---|---|
| FLIGHT | 3.4 |
| RACE | 5.7 |
| CROWD | 7.5 |
| BATTLE | 8.2 |

The few pictures are what an Apple II can draw. The original core wasn't measured on the handheld. **By an older calculation, which came out too low,** it needs 44 % of a processor core, and this one 17 %. The measured load was much higher than that.

Compared with the version before, this one writes far fewer log lines and no longer crashes when it is closed.

A clean build of what is here ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `46D6DE63`.

A build made from what is here, byte for byte the same, ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Picture:** the calculation of the television colours is faster.
- **Sound:** a speech chip that isn't used costs nothing any more.
- **Two faults fixed:** about 120 useless log lines a second, and a crash when the core is closed.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No other file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/applewin_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)).

This isn't a release by the makers of AppleWin. Please don't report problems with it to them.
