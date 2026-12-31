# Neo Geo CD: NeoCD, PurCore build (PNEOCD)

[All cores](../../README.md) · [Results](../../RESULTS.md)

[NeoCD](https://github.com/libretro/neocd_libretro) by Fabrice Martinez and the libretro team, at commit
`b1e04c738cb48a1dae0574b8877f6a116d270ca1`, plus [h700.patch](h700.patch).

**[Download](../../downloads/h700-neo-geo-cd-neocd-1.zip)** (choose "Download raw file" on that page). No games and no BIOS files are included.

**Tested on: RG35XX SP**

<!-- score -->
**In short:** Full speed with at most 27 % of one processor core. By calculation the usual core is fast enough too, so this one leaves more room, most of all for games that change sprites on every line. **No commercial use.**

## Score

| Points | Before (PC) | After (PC) | RG35XX SP |
|---|---|---|---|
| **Out of 100** | 78 | **91** | **90** |
| Runs, up to 10 | 10 | 10 | 10 |
| Faults, up to 15 | 15 | 15 | 15 |
| Speed, up to 25 | 25 | 25 | 25 |
| Stutter, up to 15 | 6 | 15 | 15 |
| Battery, up to 15 | 9 | 13 | 12 |
| Accuracy, up to 20 | 13 | 13 | 13 |

"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.

Still to gain: No other game tried. Saved states not tried on the handheld. [How the points are given](../../SCORES.md).
<!-- /score -->

## Results

Everything here is for the [Neo Geo CD Benchmark](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/tree/main/consoles/neo-geo-cd), version 2.

### On an RG35XX SP

It ran the whole benchmark at **full speed:** 42.4 seconds instead of 42.3, with 30 pictures a second in every scene and the right check number.

- The busiest part took 25 % of one processor core on average, and at most 27 %.
- The time was taken from pictures of the screen, to about half a second. The sound output was running, but nobody has listened to it yet.
- **Saved states, continuing later and "Restart" weren't tried there.** The usual core wasn't measured there.
- This run was made with our own system. Other firmwares are untested, see the [main page](../../README.md).

### On a computer

By calculation, load at one place in each scene as a share of one processor core at 1512 MHz. **These numbers are calculated, not measured.**

| Scene | Usual core | This core |
|---|---|---|
| FLIGHT | 84 % | **23 %** |
| RACE | 63 % | **20 %** |
| CROWD | 61 % | **23 %** |
| BATTLE | 27 % | **20 %** |

- **This core probably won't look faster in the benchmark.** By calculation the usual core already reaches full speed there. The gain is room for a lower clock, for the battery, and for games that change their sprites on every line of the picture.
- A smaller part of the gain comes from the compiler: the original source, built in the same way, needs 66, 53, 49 and 22 %.
- A clean build of what is here (the same file as in the download) ran the whole benchmark on a computer, as ARM code in a simulated processor (qemu). All 3,500 pictures and the sound were exactly the same as from the original core, with the right check number `1E1F7785`.
- Saved states work in a fresh start, also between this core and the original one in both directions. Pictures and sound after that were the same as without a stop.
- 2,322 pictures with random sprites, changed at random moments, were the same in both cores.
- **No bought game, no save inside a game and no real BIOS was tried.**

The file in the download itself ran on an RG35XX SP in the night of 2026-12-27 to 28: our benchmark reached its result page with the right check number.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../README.md).

## What was changed

- **Sprite list:** each line of the picture looks for its sprites itself, eight at a time. After a change only the changed sprites and those chained to them are worked out again, not all 381.
- **Drawing:** the 16 points of a sprite line are drawn at once, also when it is shrunk or mirrored.
- **One piece:** the whole core is compiled together.

## Install in RetroArch

1. Unpack the download.
2. Copy `neocd_h700_libretro.so` to the folder of RetroArch's cores and `neocd_h700_libretro.info` to its core info folder. RetroArch
   shows both under Settings > Directory. The core that is already there stays as it is.
3. Choose Load Core, then "Neo Geo CD (NeoCD for H700)", then your game.

These steps are untested on a handheld. Make a backup of your saves first.

No BIOS is needed, the core has a simple one of its own. It opens `.cue` and `.chd` files. Saved states only fit the kind of BIOS they were made with.

<details>
<summary><b>Build</b></summary>

`./build.sh` gets the original source and the compiler, puts the patch in, and builds `out/neocd_libretro.so`.
What it needs is on the [main page](../../README.md#build).

</details>

## License

**No commercial use.** NeoCD itself is under the LGPL-3.0, and so are our changes. But the emulator of the Z80 processor in it, by Juergen Buchmueller, is an old version that was given away "for non-commercial purposes" only. So this core **may not be bundled with anything that is sold**. The texts are in [LICENSE](LICENSE) and [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt). Parts by others: [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

This isn't a release by the makers of NeoCD. Please don't report problems with it to them.
