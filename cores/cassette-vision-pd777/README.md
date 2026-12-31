# Cassette Vision: PD777, PurCore build (PCASSETTEVISION)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PD777](https://github.com/W88DodPECuThLOl/PD777) by 猫大名ねこ猫 (W88DodPECuThLOl), at commit
`27a1daa83987c7c46431f7a2a790cb5fb2d8ebd7`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-cassette-vision-pd777-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 21 % of one processor core. Speed, sound and buttons repaired.

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 60 | **83** | **83** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 0 | 10 | 10 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 7 | 15 | 15 |
| Battery, up to 15 | 8 | 13 | 13 |
| Accuracy, up to 20 | 10 | 10 | 10 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: Saved states. No other program tried. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**On an RG35XX SP:** full speed in the whole benchmark, 42.5 seconds instead of 42.0, with at most 21 % of one processor core, and the right check number (`3A0D3344`). The time was taken from pictures of the screen, to about half a second. The original core wasn't measured there. The sound output was running, but nobody has listened to it yet.

By calculation, not measured: load in the [Cassette Vision Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/cassette-vision), as a share of one processor core at 1512 MHz:

| Scene | Original, for each picture of the console | This core |
|---|---|---|
| FLIGHT | 71 % | **15 %** |
| RACE | 74 % | **15 %** |
| CROWD | 74 % | **16 %** |
| BATTLE | 78 % | **15 %** |

- The original works through about four pictures at a time. If a player asks for a new picture 60 times a second, that is 296 to 327 % of a processor core, and the handheld can't keep up above 100 %.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,400 pictures were exactly the same as from the original core, and the check number was right.
- The new drawing code also gave the same result as the old one for 400,000 random picture rows.
- **No Cassette Vision game that was sold has been tried,** nor the light gun and the paddles. Nobody has listened to the sound. It is as quiet as in the original.

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Emulated processor:** the next instruction is looked up in a table instead of being searched for among up to 145 patterns.
- **Picture:** each row is drawn figure by figure, instead of asking every figure for each of the 91 points. Rows without figures are left alone.
- **Repair:** the original named no speed, worked through about four pictures at a time, gave its sound only to some players ("audio callback") and didn't ask for the buttons. Now one picture with its sound comes at a time, 59.83 a second. So speed, sound and buttons should be right in every player. We saw the game in NextUI's player on a computer.

## Install in RetroArch

1. Unpack the download.
2. Copy `pd777_h700_libretro.so` to the folder of RetroArch's cores and `pd777_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Cassette Vision (PD777 for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

It opens `.bin777` files, with the pictures in a `.ptn777` file of the same name beside them. If a `.zip` doesn't start, unpack it first. No other files are needed. This emulator has no saved states.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/pd777_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

The core and our changes to it: MIT ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of PD777. Please don't report problems with it to them.
