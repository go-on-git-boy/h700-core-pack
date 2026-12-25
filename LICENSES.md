# Licenses and bundling

[Back to the main page](README.md)

This pack is free. We make no money with it, and nobody should.

Every core keeps the license of the original emulator, and our changes to it are under the same license. The text is in
each core's folder. Most of them (GPL and BSD) let anyone pass copies on, even for money, and don't allow us to forbid that. **The
3DO core, the CD-i core, the Super Nintendo core and the Neo Geo CD core are the exceptions: their licenses, or the license of a part in them, forbid every commercial use.**
The build scripts in `scripts/` belong to the source of the cores, so they stay under a license that fits all of them, the
[MIT license](scripts/LICENSE). Our own test programs, such as the Fight Test, are free for any noncommercial use and not for
sale: [PolyForm Noncommercial 1.0.0](cores/dreamcast-flycast/benchmark/LICENSE).

## Bundling with consoles and games

We are happy to see our work come along with a console or a game, also with one that is sold, as long as nobody is charged extra
for our work. **You don't need to ask us:** whoever keeps to the rules below, makers and sellers of handhelds included, already has our permission.
It covers only our own work. The licenses of the emulators have their own rules. What that means for each part:

- **Cores:** each core's own license decides, and we can't change it. The cores under the GPL may be bundled, if the
  license text and the source, with our changes, come along or are offered as the GPL asks. mGBA (MPL) and TIC-80 (a part of it is under the LGPL) ask for the same. The X16 core (BSD) needs only its
  license text. **The 3DO core, the CD-i core, the Super Nintendo core and the Neo Geo CD core may not be bundled with anything that is sold.** For Apple II, BBC Micro and Jaguar, a core that
  you build contains system programs of others, and we can't allow you to pass those on.
- **Our test programs:** allowed by an [extra permission](cores/dreamcast-flycast/benchmark/BUNDLING.md).

## Why four cores have no download

Apple II, BBC Micro, Commodore 128 and Jaguar have no finished core here, because it would contain system programs of Apple, Acorn, Commodore and Atari.
You can build them yourself with the script on their pages.
