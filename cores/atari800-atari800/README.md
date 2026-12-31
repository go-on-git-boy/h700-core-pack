# Atari 8-bit computers: Atari800, PurCore build of the usual core (PA800)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Atari800](https://github.com/libretro/libretro-atari800) by Petr Stehlik and the Atari800 team, at commit
`6e9be66945185083ad5eb58c19c22383a54b9f41`, unchanged.

**[Download](../../downloads/h700-atari800-atari800-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 11 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **89** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 15 |
| Battery, up to 15 | 14 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Atari 800](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/atari800) | **42.2** seconds, full speed is 42.0 | up to 11 %<br>10 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `662C769A`.
- **The file in the download is built by us from the source below, so that it also starts on older systems. libretro's build of the same version is the one that ran on the handheld.**
- On a computer, as ARM code in a simulated processor (qemu), libretro's file and ours both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- The handheld test noted no fault with saving, loading, "Restart" or leaving and going on later. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `atari800_h700_libretro.so` to the folder of RetroArch's cores and `atari800_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Atari 8-bit computers (Atari800 for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed, the core has free replacements (Altirra). It can use the original ones, such as `ATARIXL.ROM`, from the system folder. They aren't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/atari800_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-2.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Atari800. Please don't report problems with it to them.
