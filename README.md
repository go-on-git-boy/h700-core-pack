# H700 core pack

**Total: 26 cores** (23 tested on an RG35XX SP, 3 on a PC only)

**Benchmarks run on the RG35XX SP: 63 of 295 (21 %)**, counting only those that reached their result page on the handheld ([list](https://github.com/go-on-git-boy/emulator-benchmark-roms/blob/main/RG35XXSP.md)).

**[ZIP builder](https://go-on-git-boy.github.io/h700-core-pack/)**: pick the cores and [PurMark Emulation Benchmarks](https://github.com/go-on-git-boy/emulator-benchmark-roms) you want and get them in one ZIP.

Emulator cores made faster for handhelds with the **Allwinner H700** chip, such as the Anbernic RG35XX SP.
Each core is the original emulator plus our changes, with a script that builds it.

**More:** [results](RESULTS.md) · [scores](SCORES.md) · [license, BIOS and size of every core](CORE-INFO.md) · [PurMark Emulation Benchmarks](https://github.com/go-on-git-boy/emulator-benchmark-roms)

## Cores

<!-- scores -->
**[Score](SCORES.md)** out of 100: the original core on a PC / with our changes on a PC / **with our changes on the RG35XX SP**.

On a PC the average of 23 cores went from 51 to 79. The best one on the handheld is the Arduboy core with 91. "–": no number yet, "+": at least, "ᴴ": the original was only measured on the handheld.
<!-- /scores -->

Tap a core's name for its page, with what is better, how to install it and what isn't tested. **No games and no BIOS files are included.**

### Tested on an RG35XX SP

Measured from start to end on the handheld.

| System and core | Score | Get it |
|---|---|---|
| **PlayStation Portable**<br>[PPSSPP](cores/psp-ppsspp/README.md) | – / 70 / **59** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-psp-ppsspp-3.zip) |
| **Nintendo 64**<br>[Mupen64Plus-Next](cores/n64-mupen64plus-next/README.md) | 25+ᴴ / 74 / **66** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-n64-mupen64plus-next-5.zip) |
| **Super Nintendo**<br>[Snes9x](cores/snes-snes9x/README.md) | 79 / 83 / **82** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-snes-snes9x-1.zip)<br>no commercial use |
| **Dreamcast**<br>[Flycast](cores/dreamcast-flycast/README.md) | 34ᴴ / 58 / **58** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dreamcast-flycast-2.zip) |
| **Neo Geo CD**<br>[NeoCD](cores/neo-geo-cd-neocd/README.md) | 78 / 91 / **90** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-neo-geo-cd-neocd-1.zip)<br>no commercial use |
| **3DO**<br>[Opera](cores/3do-opera/README.md) | 38 / 75 / **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-3do-opera-2.zip)<br>no commercial use |
| **Atari Jaguar**<br>[Virtual Jaguar](cores/jaguar-virtualjaguar/README.md) | 36 / 73 / **74** | [build it yourself](cores/jaguar-virtualjaguar/README.md) |
| **NEC PC-FX**<br>[Beetle PC-FX](cores/pcfx-beetle/README.md) | 42 / 73 / **69** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pcfx-beetle-2.zip) |
| **Philips CD-i**<br>[CDi 2015](cores/cdi-mame2015/README.md) | 15 / 76 / **72** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-cdi-mame2015-1.zip)<br>no commercial use |
| **Cassette Vision**<br>[PD777](cores/cassette-vision-pd777/README.md) | 60 / 83 / **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-cassette-vision-pd777-1.zip) |
| **Arduboy**<br>[Arduous](cores/arduboy-arduous/README.md) | 33 / 91 / **91** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-arduboy-arduous-1.zip) |
| **Uzebox**<br>[Uzem](cores/uzebox-uzem/README.md) | 35 / 86 / **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-uzebox-uzem-1.zip) |
| **P/ECE**<br>[piece-emu](cores/p-ece-piece-emu/README.md) | 34 / 81 / **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-p-ece-piece-emu-1.zip) |
| **Dingoo A320**<br>[DingooEmu](cores/dingoo-a320-dingooemu/README.md) | 71 / 87 / **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dingoo-a320-dingooemu-1.zip) |
| **Commodore 128**<br>[VICE x128](cores/c128-vice-x128/README.md) | 66 / 80 / **79** | [build it yourself](cores/c128-vice-x128/README.md) |
| **Apple II**<br>[AppleWin](cores/apple2-applewin/README.md) | 72 / 88 / **79** | [build it yourself](cores/apple2-applewin/README.md) |
| **BBC Micro**<br>[b2](cores/bbc-b2/README.md) | 65 / 76 / **74** | [build it yourself](cores/bbc-b2/README.md) |
| **Commander X16**<br>[x16emu](cores/x16-x16emu/README.md) | 36 / 78 / **76** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-x16-x16emu-2.zip) |
| **PICO-8**<br>[FAKE-08](cores/pico8-fake08/README.md) | 56 / 82 / **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pico8-fake08-2.zip) |
| **MicroW8**<br>[uw8](cores/microw8-uw8/README.md) | 65 / 77 / **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-microw8-uw8-1.zip) |
| **Quake**<br>[TyrQuake](cores/quake-tyrquake/README.md) | 40 / 67 / **62** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake-tyrquake-2.zip) |
| **Quake II**<br>[vitaQuakeII](cores/quake2-vitaquake2/README.md) | 11 / 61 / **53** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake2-vitaquake2-3.zip) |
| **Doom**<br>[PrBoom](cores/doom-prboom/README.md) | 31 / 58 / **65** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-doom-prboom-2.zip) |

### Tested on a PC only

A whole run on a computer. These haven't run on the handheld yet.

| System and core | Score | Get it |
|---|---|---|
| **Game Boy Advance**, also Game Boy and Game Boy Color<br>[mGBA](cores/gba-mgba/README.md) | 81 / 84 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gba-mgba-1.zip) |
| **Game Boy Advance**<br>[gpSP](cores/gba-gpsp/README.md) | 77 / 85 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gba-gpsp-1.zip) |
| **TIC-80**<br>[TIC-80](cores/tic80-tic80/README.md) | 57 / 77 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-tic80-tic80-1.zip) |

## Benchmark numbers

What each core gained is in short sentences on **[the results page](RESULTS.md)**, with all measured and calculated numbers.

## Install

1. Get the cores: one by one from the lists above, or several at once with the [ZIP builder](https://go-on-git-boy.github.io/h700-core-pack/).
2. Copy the core to the folder of your player's cores. Each core's page shows the steps for RetroArch.
3. Look at [the list of BIOS files](CORE-INFO.md). A few systems need one, and you can't get them here.

Make a backup of your saves first.

## Which handhelds and firmwares

**Handhelds with this chip:** Anbernic RG28XX, RG34XX, RG34XXSP, RG35XX Plus, RG35XX H, RG35XX SP, RG35XX 2024, RG35XX Pro, RG40XX H,
RG40XX V, RG CubeXX and RG SP. Only the **RG35XX SP** has been tested so far. The original RG35XX of 2022 has another chip and can't use these cores.

**Firmwares:**

- **Tested:** our own system, made of [BaseOS 2](https://github.com/pvaibhav/BaseOS/tree/feature/mainline-kernel) and a changed NextUI (not released).
- **Should work, but nobody has reported it yet:** Knulli, muOS and ROCKNIX, with RetroArch.
- **NextUI for H700:** its own player can't run Dreamcast, Nintendo 64 and PSP. [minarch-gl](https://github.com/zhangmq/minarch-gl) adds that. Not tested yet.

The speed can differ, because most firmwares use another graphics driver than ours. If you try one, please [open an issue](../../issues)
with the handheld, the firmware and how it runs.

<details>
<summary><b>What a core needs</b></summary>

They are ordinary 64-bit libretro cores. They need glibc 2.27 or newer and, for Dreamcast, Nintendo 64 and PSP, OpenGL ES 3 through
the program that runs them. The first version of our Dreamcast core did start and draw in RetroArch 1.22.2 on a simulated 64-bit ARM computer.

</details>

## Build

On Debian or Ubuntu:

```sh
sudo apt install git make cmake ninja-build xxd python3-venv binutils-aarch64-linux-gnu libgles-dev libegl-dev
./cores/dreamcast-flycast/build.sh     # or another core's folder, result in out/
```

The Dingoo A320 core also needs [rustup](https://rustup.rs). The scripts download the compiler and the exact version of the original source.
Check sums of the downloads: [SHA256SUMS.txt](downloads/SHA256SUMS.txt).

## License

This pack is free. We make no money with it, and nobody should. Every core keeps the license of the original emulator.

**You don't need to ask us** if you want to bundle our work with a handheld, a console or a game: whoever keeps to the rules already has our
permission. **The 3DO, CD-i, Super Nintendo and Neo Geo CD cores may not be bundled with anything that is sold.** The rules for every part are in [LICENSES.md](LICENSES.md).

This project isn't connected to Anbernic, Allwinner, Sega, Nintendo, Sony, NEC, Apple, Acorn, Atari, Philips, SNK, Lexaloffle, or the makers of the firmwares and emulators named here.
