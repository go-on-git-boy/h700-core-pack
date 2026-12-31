# NEC PC-98: Neko Project II kai, PurCore build of the usual core (PPC98)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[Neko Project II kai](https://github.com/libretro/NP2kai) by the Neko Project II team, AZO and others, at commit
`1f9d90c521670ad9dc1df170786f0b854eab8815`, unchanged.

**There is no finished core to download.** Its parts have licenses that don't all fit together. You can build it yourself, see below.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 32 % of one processor core. The usual core, not changed by us. **No commercial use.**

## Score

| Points | RG35XX SP |
|---|---|
| **Out of 100** | **84** |
| Runs, up to 10 | 10 |
| Faults, up to 15 | 13 |
| Speed, up to 25 | 25 |
| Stutter, up to 15 | 14 |
| Battery, up to 15 | 12 |
| Accuracy, up to 20 | 10 |

This core was only measured on the handheld, not on a computer.

Still to gain: Processor use. Other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [NEC PC-98](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/computers/pc98) | **42.5** seconds, full speed is 42.0 | up to 32 %<br>26 % on average |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `D463AF13`.
- **A finished file ran on the handheld.** It is an official build of libretro ([buildbot.libretro.com](https://buildbot.libretro.com/nightly/linux/aarch64/latest/)) from December 2026.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- It has no saved states. Nobody listened to the sound there.
- Known fault: no saved states in NextUI's player.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- Nothing.

## Install in RetroArch

Build it as below, and copy the result from `out/` to the folder of RetroArch's cores. Make a backup of the core that is there.

No BIOS file is needed for our benchmark. Many games want `bios.rom` and `FONT.ROM` in the folder `np2kai` of the system folder. They aren't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, and builds `out/np2kai_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

**No commercial use.** A sound part in it (fmgen by cisc) may only be used without charge. So this core **may not be bundled with anything that is sold**. Text: [LICENSE](LICENSE). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of Neko Project II kai. Please don't report problems with it to them.
