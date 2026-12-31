# Neo Geo AES: Geolith, PurCore build of the usual core (PAES)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Geolith](https://github.com/libretro/geolith-libretro) by Rupert Carmichael, at commit
`b165a0dfbfcb3b048f6da3f61cbeab2cc57f9a43`, unchanged.

**[Download](../../downloads/h700-neo-geo-geolith-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 77 % of one processor core. The usual core, not changed by us.

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **75** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 15 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 7 |
| Battery, up to 15 | 8 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Neo Geo AES](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/neo-geo) | **42.6** seconds, full speed is 42.3 | up to 77 %<br>71 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `1E1F7785`.
- **The file in the download ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

1. Unpack the download.
2. Copy `geolith_h700_libretro.so` to the folder of RetroArch's cores and `geolith_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Neo Geo AES (Geolith for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

**This file needs glibc 2.33 or newer.** On an older system, build it yourself: the build below only needs 2.27.

Real games need `aes.zip` (or `neogeo.zip`) in the system folder. It isn't included. Our benchmark brings its own free start files.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/geolith_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

BSD-3-Clause ([text](LICENSE)). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Geolith. Please don't report problems with it to them.
