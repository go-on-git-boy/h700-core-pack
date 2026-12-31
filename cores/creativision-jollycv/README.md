# CreatiVision and My Vision: JollyCV, PurCore build (PCREATIVISION)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[JollyCV](https://github.com/libretro/jollycv) by Rupert Carmichael, at commit
`2790d59c7194d29e83f8603ffd7e9da17f11575e`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-creativision-jollycv-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** 97 % speed with at most 36 % of one processor core. Two small repairs of ours, not faster.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **83** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 24 |
| Stutter, up to 15 | 12 |
| Battery, up to 15 | 12 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**This core isn't faster than the original.** It has two small repairs, so that the game starts and runs at the right speed.

| Benchmark | Time | Load |
|---|---|---|
| [CreatiVision](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/creativision) | **41.8** seconds, full speed is 42.0 | up to 36 % |
| [My Vision](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/my-vision) | **43.2** seconds, full speed is 42.2 | up to 22 %<br>21 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `1A0EFE3C`, `131906C6`.
- **The file in the download ran on the handheld.** It is our own build, with the patch here.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole CreatiVision benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- My Vision ran in the usual JollyCV, without our repairs. This one ran the same benchmark on a computer, with the right check number.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Start:** the core also knows the file of a self-made game that isn't in its list.
- **Speed:** it now says that the CreatiVision shows 50 pictures a second, as in Europe. Before, NextUI's player ran it 18 % too fast.

## Install in RetroArch

1. Unpack the download.
2. Copy `jollycv_h700_libretro.so` to the folder of RetroArch's cores and `jollycv_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "CreatiVision and My Vision (JollyCV for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The core needs `bioscv.rom` in the system folder. It isn't included. Our benchmark ran with a small start program of our own.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/jollycv_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

BSD-3-Clause ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of JollyCV. Please don't report problems with it to them.
