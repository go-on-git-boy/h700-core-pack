# Super A'can: Funacan, PurCore build of the usual core (PACAN)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Funacan](https://github.com/grgoruzicanin/funacan-libretro) by Grgo Ružičanin, at commit
`7517ca0727d79dee9bbf2af34749cde40ea89f46`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-super-acan-funacan-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 54 % of one processor core. One small change of ours, not faster.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **79** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 11 |
| Battery, up to 15 | 10 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**This core isn't faster than the original.** One small change of ours: it also takes the free start files of our benchmark games.

| Benchmark | Time | Load |
|---|---|---|
| [Super A'can](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/super-acan) | **42.2** seconds, full speed is 42.0 | up to 54 %<br>47 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `7B87F23C`.
- **The file in the download ran on the handheld.** It is built by us from the source below.
- On a computer, as ARM code in a simulated processor (qemu), it ran the whole benchmark with the right check number.
- Saving, loading, "Restart" and leaving and going on later weren't tried on the handheld. Nobody listened to the sound there.
- **Our benchmark made no sound in this emulator** on a computer. We don't know why.
- Known fault: our benchmark is silent in it.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Start files:** the core also takes the free start files of our benchmark games. Nothing else is changed.

## Install in RetroArch

1. Unpack the download.
2. Copy `funacan_h700_libretro.so` to the folder of RetroArch's cores and `funacan_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Super A'can (Funacan for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The core needs the four start files `internal_68k.bin`, `internal_6502_1.bin`, `internal_6502_2.bin` and `umc6650.bin` in the folder `funacan` of the system folder. The real ones aren't included. The download of our benchmark brings its own free ones, which this core takes.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/funacan_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-3.0-or-later ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Funacan. Please don't report problems with it to them.
