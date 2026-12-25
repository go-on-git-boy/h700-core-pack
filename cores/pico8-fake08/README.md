# PICO-8: FAKE-08 for the H700

[FAKE-08](https://github.com/jtothebell/fake-08) by jtothebell and contributors, with z8lua and zepto8 by Sam Hocevar, at commit
`814991a2571ad3970e386cef48f3b148aa1c27b9`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-pico8-fake08-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

## Results

Everything here is for the [PICO-8 Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/engines/pico8), version 2.

### On an RG35XX SP

| | Usual FAKE-08 core | This core |
|---|---|---|
| Time for the whole run (42 seconds is full speed) | 55.1 seconds | **42.7 seconds** |
| Speed | 76 % | **98 %** |
| Highest load of one processor core | 57 % | 47 % |

- The check number was right (`E079A451`).
- "Restart" started the same game again.
- **Saved states don't bring a game back yet,** and neither do those of the usual core. The program's own memory is missing in them. So don't rely on them for your progress.

The usual core used only about half of a processor core and was slow all the same: a game with 30 pictures a second does all its work in every second call, and that call took too long.

### On a computer

By calculation, average load at three places of the run, as a share of one processor core at 1512 MHz. **These numbers are calculated, not measured.**

| Place | Original | This core |
|---|---|---|
| FLIGHT, from picture 300 | 73 % | **33 %** |
| RACE, from picture 900 | 41 % | **20 %** |
| CROWD, from picture 1,800 | 45 % | **23 %** |

- On a computer, all 3,300 pictures and the sound of the benchmark were the same as from the original core.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu), and showed the right check number `E079A451`, also after a restart in the middle.
- 150 random test programs, with sums, loops, tables and texts, gave the same pictures and values as the original, apart from the repair of `cos` below.
- **Not tried:** other PICO-8 games and the option for double size.

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Program interpreter:** the original compiles it without any optimisation, because loops broke with it. The sums behind that are written safely now, and the optimisation is on. It also jumps from one instruction straight to the next.
- **A thread of its own:** if a step of the game isn't finished in time, the picture before stays on the screen and the new one comes 1/60 of a second later. The sound goes on. While a step is fast, nothing comes later than before.
- **Repair, "Restart":** it starts the same game again. In the original it ended on the start page of FAKE-08.
- **Repair, `cos(0)` and `cos(1)`:** the original read past the end of a table, so the result could be wrong.

## Install in RetroArch

1. Unpack the download.
2. Copy `fake08_h700_libretro.so` to the folder of RetroArch's cores and `fake08_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "PICO-8 (FAKE-08 for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No other file is needed. It opens `.p8` and `.p8.png` files. This core isn't made or approved by Lexaloffle, the makers of PICO-8.

## Build

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/fake08_libretro.so`.
What it needs is on the [main page](../../README.md#build).

## License

The core and our changes to it: MIT ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of FAKE-08. Please don't report problems with it to them.
