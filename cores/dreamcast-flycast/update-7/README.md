# Dreamcast: Flycast for the H700, update 7

The next version of our [Dreamcast core](../README.md), from the same original:
[Flycast](https://github.com/flyinghead/flycast) by flyinghead and contributors, at commit
`6c97987589022eb883dcdc02c02ed69f1c44d247`, plus [h700.patch](h700.patch). The patch holds all changes, also those of the
version before.

**[Download](../../../downloads/h700-dreamcast-flycast-2.zip)** (choose "Download raw file" on that page). No games and no BIOS
files are included.

**Tested on: RG35XX SP.** This is the version we recommend now.

## Results on an RG35XX SP

[Dreamcast Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/dreamcast), version 2, which is much harder than version 1: **score 989 of 1000**, and 988 in a second
run. The check number was right (`AD7C3860`).

| Scene | Speed | Pictures a second (lowest) |
|---|---|---|
| STAGE | 97 % | 29.2 (24) |
| FIGHT | 100 % | 30.0 (30) |
| TEAM | 99 % | 29.7 (28) |
| SUPER | 99 % | 29.5 (28) |

- The version before wasn't measured with version 2 on the handheld. No bought game was measured with update 7 yet.
- The sound output was running, but nobody has listened to it yet.

The file that ran on the handheld was our own earlier build of the same changes. The download is a fresh, clean build and hasn't run on the handheld itself.

The handheld tests were made on an RG35XX SP with our own system. Other firmwares are untested, see the [main page](../../../README.md).

## Results on a computer

Measured on a computer that was slowed down to about the speed of the handheld. Runs differ by 1 to 2 pictures a second.

| Test | Version before | Update 7 |
|---|---|---|
| 100 pictures that change all the time, as in Marvel vs. Capcom 2 | 61 % speed, 20 pictures a second | 67 %, 24 |
| The same, slowed down less | 76 %, 24 | 93 %, 30 |
| A scene of thousands of small pieces, as in Mat Hoffman's Pro BMX | 52 %, 9 | 70 %, 19 |
| First scene of the [Dreamcast Benchmark](https://github.com/go-on-git-boy/emulator-benchmark-roms/tree/main/consoles/dreamcast), version 2 | 57 %, 4.4 | 69 %, 9.9 |
| Fight Test | 93 %, 29 | 95 %, 32 |

The whole Dreamcast Benchmark, version 2, ran right on a computer (check number `AD7C3860`). The file in the download also ran it from start to
end as ARM code in a simulated processor (qemu), without the drawing, and had the same number in its memory.

## What is new

- **Heavy scenes:** small pieces that look alike are drawn together, also see-through ones where the order allows it. Two more
  processor cores do the sorting.
- **The emulated console goes on** as soon as its picture data has been read. It no longer waits for the sorting.
- **Pictures that change all the time** are compared before use. One that was only written again with the same content isn't
  loaded again.
- **Left-out pictures:** none is left out while the emulated console doesn't have to wait for the drawing.

## Install, build and license

Install it like the [version before](../README.md#install-in-retroarch-knulli-muos-rocknix-and-others). It has the same file name and
takes its place. Keep the old file, so that you can go back. Use the same core options.

`./build.sh` in this folder builds it, result in `out/flycast-update-7/`.

GPL-2.0-or-later ([text](../LICENSE)). The libraries in it: [THIRD-PARTY-LICENSES.txt](../THIRD-PARTY-LICENSES.txt).
