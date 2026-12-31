# CHIP-8, S-CHIP and XO-CHIP: JAXE, PurCore build of the usual core (PCHIP8)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[JAXE](https://github.com/kurtjd/jaxe) by Kurtis Dinelle, at commit
`c767afd785e01a15bcd575a2d93b737add82b675`, unchanged.

**[Download](../../downloads/h700-chip8-jaxe-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with 2 % of one processor core on average. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **at least 75** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | – |
| Battery, up to 15 | 15 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer. "At least": a part wasn't measured and got no points.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [CHIP-8 (XO-CHIP)](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/engines/chip8) | **42.2** seconds, full speed is 42.0 | up to 4 %<br>2 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `7204`.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), libretro's file and ours both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading, "Restart" and leaving and going on later weren't tried on the handheld. Nobody listened to the sound there.
- "Up to" is a share of the clock speed at that moment, so at full clock it is less. The average is worked out for 1512 MHz.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `jaxe_h700_libretro.so` to the folder of RetroArch's cores and `jaxe_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "CHIP-8, S-CHIP and XO-CHIP (JAXE for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/jaxe_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

MIT ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of JAXE. Please don't report problems with it to them.
