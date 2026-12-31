# Pokemon mini: PokeMini, PurCore build of the usual core (PPKM)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[PokeMini](https://github.com/libretro/PokeMini) by JustBurn, at commit
`78656d4615691c393e65e48672ce5fff5b1f97d3`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-pokemon-mini-pokemini-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 22 % of one processor core. The usual core, not changed by us.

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

Still to gain: Processor use. Saved states and other games not tested by us. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

**We didn't change this core.** It is the usual one, and it is here because it is fast enough for our benchmark on the handheld. If we make a faster one, that takes its place.

| Benchmark | Time | Load |
|---|---|---|
| [Pokemon mini](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/handhelds/pokemon-mini) | **42.3** seconds, full speed is 42.0 | up to 22 % |

"Load" is the load of one processor core at 1512 MHz. The time is taken from pictures, to about half a second. The screen shows 59.5 pictures a second instead of 60, so half a second more is still full speed.

- The check number was right: `0ADBA254`.
- **The file in the download ran on the handheld.** It is the one that comes with [NextUI v6.15.0-pvaibhav.7](https://github.com/pvaibhav/NextUI/releases/tag/v6.15.0-pvaibhav.7). The file on the handheld is the same program, only a table of names inside is a few letters longer.
- On a computer, as ARM code in a simulated processor (qemu), that file and a fresh build from the script here both ran the whole benchmark with the right check number. All pictures and the sound were exactly the same, so this is the right source.
- Saved states weren't tested on the handheld. Nobody listened to the sound there.
- **No bought game was tried by us.**

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **By us:** nothing.
- **By NextUI:** build settings for this chip. NextUI changed one thing: a saved state that is loaded in the first pictures waits until the core is ready, so that the sound comes back..

## Install in RetroArch

1. Unpack the download.
2. Copy `pokemini_h700_libretro.so` to the folder of RetroArch's cores and `pokemini_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Pokemon mini (PokeMini for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS file is needed, the core has a free replacement. It can use `bios.min` if it is in the system folder. It isn't included.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/pokemini_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

GPL-3.0-or-later ([text](LICENSE)).

This isn't a release by the makers of PokeMini. Please don't report problems with it to them.
