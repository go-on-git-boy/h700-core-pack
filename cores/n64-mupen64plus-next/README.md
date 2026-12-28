# Nintendo 64: Mupen64Plus-Next for the H700

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Mupen64Plus-Next](https://github.com/libretro/mupen64plus-libretro-nx) by m4xw, gonetz, the Mupen64Plus team and contributors, at commit
`8623e490a8773fcb6c10f424cebbdb0ac44e88ea`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-n64-mupen64plus-next-7.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Score 661 of 1000 in version 5 of our benchmark with the Run Ahead option on (release 5: 499), so about two thirds speed there. With it on, the controls act one picture later. In the easier version 3, release 5 scored 994. Uses two processor cores. Part of the speed needs our own player.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | at least 25ᴴ | **74** | **66°** |
| Runs, up to 10 | 7 | 7 | 7 |
| Faults, up to 15 | 8 | 15 | 15 |
| Speed, up to 25 | 0 | 25 | 25 |
| Stutter, up to 15 | 0 | 9 | 7 |
| Battery, up to 15 | – | 9 | 3 |
| Accuracy, up to 20 | 10 | 9 | 9 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld. °: measured with the version before. ᴴ: the original was only measured on the handheld. "At least": a part wasn't measured and got no points.

Still to gain: Processor use: more than one whole core. Needs our own player for part of the speed. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [N64 Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/n64).

### This version, on an RG35XX SP

In version 5 of the benchmark, the newest one, with the core option **"Split Driver: Run Ahead"** turned on, it scored **661 of 1000** (660, 665 and 659 in three runs). The check number was right (`A92DDF01`). Release 6 scored **556** there in the same night, and release 5 **499**.

- So this benchmark still runs at only about two thirds speed.
- **Run Ahead is off from the start.** With it on, the controls act one picture later. Turn it on in the core's options and start the game again.
- With it off, this release hasn't run on the handheld.
- Saving and loading a state with Run Ahead were tried on a computer only. Reset, cheats and real games weren't tried.

With Run Ahead the emulated console starts the next picture while this one is shown, never more than one ahead.

The sections below are about release 5 and older, in version 3 of the benchmark. Its numbers can't be compared with version 5.

### Release 5, on an RG35XX SP

It scored **994 of 1000** in version 3, and 993 in a second run. The version before had 977 and 976. The check number was right each time (`EA819064`).

| Scene | Release 5 | Version before |
|---|---|---|
| WORLD | **99 % speed** | 99 % |
| CROWD | **99 %** | 99 % |
| EFFECTS | **99 %** | 94 % |
| SPLIT | **100 %** | 98 % |

- The slowest second of every scene still had 29 of 30 pictures.
- The busiest part took 64 % of one processor core on average, and at most 81 %.
- Saving and loading a state, continuing later and "Restart" worked. The sound output was running, but nobody has listened to it yet.

### Release 5, on a computer

It is made for the scene EFFECTS, where the graphics chip is the limit and not the processor. The program that the chip runs for every textured point of the picture is shorter now. By calculation a typical one takes 3.5 cycles instead of 6.5, for this chip (Mali-G31) but with another driver than the handheld's.

- Preparing these programs takes about 20 % longer, so a scene could start slightly later the first time.
- The picture is almost the same as before: about 2.3 % of the points differ by the smallest step (1 of 255). In each picture up to three points differ more, at the edges of textures. In 2 pictures that we compared with the file in the download, it was one point.
- With that rounding taken out, all pictures of the benchmark were exactly the same as from the version before.
- A saved state of the version before can be loaded.
- The load of the processor is as in the version before, see below.
- No real games were tried.

<details>
<summary><b>Version before, on an RG35XX SP</b></summary>

It scored **977 of 1000** in version 3 of the benchmark, and 976 in a second run. The older versions had 929 and 830. The check number was right each time (`EA819064`).

| Scene | Version before | Release 3 | Release 2 |
|---|---|---|---|
| WORLD | **99 % speed** | 97 % | 88 % |
| CROWD | **99 %** | 99 % | 95 % |
| EFFECTS | **94 %** | 94 % | 84 % |
| SPLIT | **98 %** | 82 % | 68 % |

The busiest part took up to 82 % of one processor core, in release 3 up to 99 %. Saving and loading a state and "Restart" worked. The sound output was running, but nobody has listened to it yet.

</details>

### Load of the processor

The console and the graphics driver work at the same time, on two processor cores. By calculation, load of the busiest part in version 3 of the benchmark, as a share of one processor core at 1512 MHz.
**These numbers are calculated, not measured,** and the graphics chip isn't counted.

| Scene | Release 3 | Since release 4 | Graphics driver, on another core |
|---|---|---|---|
| WORLD | 55 % | **41 %** | 15 % |
| CROWD | 54 % | **41 %** | 14 % |
| EFFECTS | 58 % | **44 %** | 15 % |
| SPLIT | 88 % | **63 %** | 24 % |

<details>
<summary><b>First version and original core, on an RG35XX SP</b></summary>

The first version was compared with the original core. Versions 1 and 2 of the benchmark have the same scenes:

| Scene | Original core: speed, pictures a second (lowest), benchmark version 1 | Our first version, benchmark version 2 |
|---|---|---|
| WORLD | 65 %, 19.5 (16) | 99 %, 29.7 (29) |
| CROWD | 66 %, 19.8 (19) | 99 %, 29.7 (29) |
| EFFECTS | 65 %, 19.5 (17) | 99 %, 29.7 (29) |
| SPLIT | 60 %, 17.8 (15) | 99 %, 29.7 (29) |
| **Score** (1000 is full speed) | **639** | **993** |

- The console itself makes 30 pictures a second in these scenes.
- **Part of the speed comes from our own changed player,** which leaves a picture out when the graphics chip is late. The player isn't in this pack. How fast the core is in RetroArch wasn't measured.
- With version 3, the core that the handheld had before our work scored **442**, also in our own player: WORLD 46 %, CROWD 50 %, EFFECTS 42 % and SPLIT 39 % speed.
- The runs on the handheld were made with our own system. Other firmwares are untested, see the [main page](../../README.md).

</details>

The file in the download ran the whole benchmark (version 3) on a computer, as ARM code in a simulated processor (qemu), and had the right check number `EA819064` in its memory. The drawing was left out in that run.

The file in the download itself is the one that ran on the handheld.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Run Ahead** (new option, off from the start): the console goes on with the next picture while this one is shown. Faster in heavy places, the controls act one picture later.
- **Handing over shapes:** the core finds the two driver extensions that let it pass shapes to the graphics chip the fast way. **Two smaller cuts** on the console thread for the depth values.
- **Textures:** the graphics chip finds the place in a texture with whole numbers, for two neighbouring points at once, wherever that gives the same result. Checks that are almost never needed share one branch.
- **Two processor cores:** the orders to the graphics driver are carried out by the program that runs the core, while the emulated console goes on in a thread of its own. No picture comes later than before. **New option "Split Graphics Driver", on from the start.** If a game makes trouble, turn it off and start the game again.
- **Drawing:** triangles that follow each other without a change of settings are sent together, in one drawing order. Each point also takes less memory on its way to the graphics driver, 52 bytes instead of 88.
- **Processor:** the check whether a game has changed its own program compares 64 bytes at a time. That is about ten times faster.
- **Graphics (GLideN64):** the depth values that go into the console's memory are written by another processor core. Copies between the graphics chip and that memory take a shorter way. A picture that didn't change isn't drawn again.
- **Sound:** the common steps of the sound programs are calculated faster.
- **Repair:** the core switches between two programs of its own. It keeps the processor's registers d8 to d15 when it does, as the rules for this processor want.
- **Saved states:** the core waits until the console exists before it loads one, for programs that go on with a game where it was left.

## Install in RetroArch

1. Unpack the download.
2. Copy `mupen64plus_next_h700_libretro.so` to the folder of RetroArch's cores and `mupen64plus_next_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Nintendo 64 (Mupen64Plus-Next for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It needs a program that offers OpenGL ES 3 to cores. A BIOS isn't needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/mupen64plus_next_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Mupen64Plus-Next. Please don't report problems with it to them.
