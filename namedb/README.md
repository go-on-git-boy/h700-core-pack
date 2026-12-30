# Game name and cartridge picture lists

Used by the Game Names and Game Pictures tools on the RG35XX SP. The handheld downloads only the list for a system you have games for.

- `names/<TAG>.tsv`: CRC32 of a game file, then its catalogue name. From the No-Intro lists in [libretro-database](https://github.com/libretro/libretro-database) (CC BY-SA 4.0).
- `art/<TAG>.tsv`: a shortened title, then the file name of its cartridge picture on the [LaunchBox Games Database](https://gamesdb.launchbox-app.com) (`J:` in front: a Japanese cartridge, used for Japanese games only). A scan of the real cartridge where there is one, else the database's fan-made clean copy of the same label; for disc consoles, the disc. This repository holds no pictures.

Rebuild with `scripts/build-namedb.py`.

`v3/` is what current builds of the tools read (the files above are for the first build): two numbers in a row stay apart ("I & II" is not "III"), and `picture|J:picture` gives a Japanese game its Japanese cartridge.
