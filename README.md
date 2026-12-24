# H700 core pack

Emulator cores made faster for handhelds with the **Allwinner H700** chip, such as the Anbernic RG35XX SP.
Each core is the original emulator plus one patch, with a test program that shows the gain and a script that builds it.

| Core | System | State |
|---|---|---|
| [Flycast](cores/dreamcast-flycast/README.md) | Dreamcast | [Download](downloads/h700-dreamcast-flycast-1.zip). Runs well on an RG35XX SP |

[<img src="cores/dreamcast-flycast/benchmark/fight-test.png" width="640" alt="Two pictures of the Fight Test, the test program for the Dreamcast core">](cores/dreamcast-flycast/README.md)

The Fight Test, our own test program for the Dreamcast core. It is not a game.

More cores follow once each of them has been played on a handheld.

**Download:** [Dreamcast core](downloads/h700-dreamcast-flycast-1.zip) (choose "Download raw file" on that page). **No games and no BIOS files are included**, and you can't get them here.

## Which handhelds

These Anbernic handhelds have this chip: RG28XX, RG34XX, RG34XXSP, RG35XX Plus, RG35XX H, RG35XX SP, RG35XX 2024, RG35XX Pro,
RG40XX H, RG40XX V, RG CubeXX and RG SP. So far, only the **RG35XX SP** has been tested.
The original RG35XX of 2022 has another chip and can't use these cores.

## Which firmwares

The cores are ordinary 64-bit libretro cores. They need glibc 2.27 or newer and, for 3D systems, OpenGL ES 3 through the
program that runs them.

| Firmware | Runs the cores with | Tested on a handheld |
|---|---|---|
| Our own system: [BaseOS 2](https://github.com/pvaibhav/BaseOS/tree/feature/mainline-kernel) and a changed NextUI (not released) | NextUI's player, changed so that cores can use the graphics chip | Yes |
| Knulli | RetroArch | Not yet |
| muOS | RetroArch | Not yet |
| ROCKNIX | RetroArch | Not yet |
| NextUI for H700 | Its own player can't run 3D cores. [minarch-gl](https://github.com/zhangmq/minarch-gl) adds that | Not yet |

"Not yet" means that it should work, but nobody has reported it. The released Dreamcast core does start and draw in
RetroArch 1.22.2 on a simulated 64-bit ARM computer. The speed can differ between firmwares, because most of them use
another graphics driver than ours. If you try one, please [open an issue](../../issues) with the handheld, the firmware and
how it runs.

## Build

On Debian or Ubuntu:

```sh
sudo apt install git cmake ninja-build python3-venv binutils-aarch64-linux-gnu libgles-dev libegl-dev
./cores/dreamcast-flycast/build.sh     # result in out/
```

The scripts download the compiler and the exact version of the original source.

## Licenses

This pack is free. We make no money with it, and nobody should.

Every core keeps the license of the original emulator, and our changes to it are under the same license. The text is in
each core's folder. Flycast's license (GPL) lets anyone pass copies on, even for money, and doesn't allow us to forbid that.
The build scripts in `scripts/` belong to the source of the cores, so they stay under a license that fits all of them, the
[MIT license](scripts/LICENSE). Our own test programs, such as the Fight Test, are free for any noncommercial use and not for
sale: [PolyForm Noncommercial 1.0.0](cores/dreamcast-flycast/benchmark/LICENSE).

### Bundling with consoles and games

We are happy to see our work come along with a console or a game, also with one that is sold, as long as nobody is charged extra
for our work. What that means for each part:

- **Cores:** each core's own license decides, and we can't change it. The Dreamcast core may be bundled under the GPL, if its
  license text and its source, with our changes, come along or are offered as the GPL asks. Some emulators, such as Snes9x,
  forbid commercial use. If a core like that joins this pack, its page will say so.
- **Our test programs:** allowed by an [extra permission](cores/dreamcast-flycast/benchmark/BUNDLING.md).

This project isn't connected to Anbernic, Allwinner, Sega, or the makers of the firmwares and emulators named here.
