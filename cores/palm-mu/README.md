# Palm: Mu, PurCore build of the usual core (PPALM)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Mu](https://github.com/libretro/Mu) by guicrith and Stephanie Gawroriski, at commit
`afaeb157b8ba38a4a9bdf426ba663f7efb2cc6f8`, unchanged.

**[Download](../../downloads/h700-palm-mu-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 20 % of one processor core. The usual core, not changed by us. **No commercial use.**

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **88** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 15 |
| Battery, up to 15 | 13 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Palm](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/palm) | **42.3** seconds, full speed is 42.0 | up to 20 %<br>19 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `D893A3BE`.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saving, loading and leaving and going on later worked on the handheld. A saved state is 17 MB, and saving it takes about 5 seconds. "Restart" wasn't tried. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `mu_h700_libretro.so` to the folder of RetroArch's cores and `mu_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Palm (Mu for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

The core needs `palmos41-en-m515.rom` in the system folder. It isn't included. Our benchmark ran with a small start program of our own.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/mu_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

**No commercial use.** Its license allows only noncommercial use. So this core **may not be bundled with anything that is sold**. Text: [LICENSE](LICENSE).

This isn't a release by the makers of Mu. Please don't report problems with it to them.
