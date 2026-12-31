# Results of every core (PurCore)

[Back to the main page](README.md) · [Scores out of 100](SCORES.md) · [All games on the RG35XX SP](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/blob/main/RG35XXSP.md)

All numbers come from our [PurMark Emulation Benchmarks](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks), free test games that play the same on
every run. Compare only numbers of the same game and version. Each core's page has the numbers of every scene.

- [In short](#in-short)
- [Measured on the RG35XX SP](#measured-on-the-rg35xx-sp)
- [Only calculated](#only-calculated)

## In short

- **PlayStation Portable**, [PPSSPP](cores/psp-ppsspp/README.md): Score 978 of 1000 in version 4 of our benchmark (the original core 880).
- **Nintendo 64**, [Mupen64Plus-Next](cores/n64-mupen64plus-next/README.md): Release 8 scored 695 of 1000 in version 5 of our benchmark with Run Ahead on, 626 without (release 6: 556, the original core: 272). Still not full speed there. Uses several processor cores. Part of the speed needs our own player.
- **Super Nintendo**, [Snes9x](cores/snes-snes9x/README.md): Full speed with at most 64 % of one processor core, the usual core 70 %. So this one only leaves more room, and only for games with the Super FX chip. **No commercial use.**
- **Game Boy Advance**, also Game Boy and Game Boy Color, [mGBA](cores/gba-mgba/README.md): Full speed with at most 55 % of one processor core, the usual core 59 %. So this one only leaves a little more room. It is the more exact of the two emulators, gpSP is the lighter one.
- **Game Boy Advance**, [gpSP](cores/gba-gpsp/README.md): gpSP's own translator to ARM code switched on, the source is unchanged. Needs 5 to 12 % of a processor core in our benchmark, by calculation, libretro's own arm64 build without the translator 29 to 35 %. Both are fast enough, so this one only leaves more room. **A gpSP that comes with a firmware can already have the translator**, as on our RG35XX SP. Then this one brings nothing new.
- **Dreamcast**, [Flycast](cores/dreamcast-flycast/README.md): Release 3 makes heavy scenes smoother: a heavy spot of Mat Hoffman's Pro BMX went to 29.8 new pictures a second on the handheld (25.6 before the last change). Release 2 scored 993 of 1000 in version 3 of our benchmark (the original core 806).
- **GameCube**, [Dolphin](cores/gamecube-dolphin/README.md): Work in progress. Our benchmark runs at about 42 of 60 pictures a second on the handheld, so it is too slow for full speed. No bought game tried.
- **Neo Geo CD**, [NeoCD](cores/neo-geo-cd-neocd/README.md): Full speed with at most 27 % of one processor core. By calculation the usual core is fast enough too, so this one leaves more room, most of all for games that change sprites on every line. **No commercial use.**
- **3DO**, [Opera](cores/3do-opera/README.md): 99 % speed. **No commercial use.**
- **Atari Jaguar**, [Virtual Jaguar](cores/jaguar-virtualjaguar/README.md): 99 % speed.
- **NEC PC-FX**, [Beetle PC-FX](cores/pcfx-beetle/README.md): 98 % speed.
- **Sega Saturn**, [YabaSanshiro](cores/saturn-yabasanshiro/README.md): **Still too slow:** 67 % speed in our benchmark, our first faster version had 57 %. "Continue" repaired.
- **Philips CD-i**, [CDi 2015](cores/cdi-mame2015/README.md): 98 % speed with at most 61 % of one processor core. By calculation the original is too heavy for the handheld. Starts in NextUI's own player, where the original crashes. **No commercial use.**
- **Cassette Vision**, [PD777](cores/cassette-vision-pd777/README.md): Full speed with at most 21 % of one processor core. Speed, sound and buttons repaired.
- **Arduboy**, [Arduous](cores/arduboy-arduous/README.md): Full speed with at most 22 % of one processor core.
- **Uzebox**, [Uzem](cores/uzebox-uzem/README.md): Full speed with at most 47 % of one processor core. By calculation the original is too heavy for the handheld.
- **P/ECE**, [piece-emu](cores/p-ece-piece-emu/README.md): Full speed with at most 24 % of one processor core. By calculation the original is too heavy for the handheld. Starts in NextUI's own player, where the original crashes.
- **Dingoo A320**, [DingooEmu](cores/dingoo-a320-dingooemu/README.md): Full speed with at most 30 % of one processor core. By calculation the original is too heavy for the handheld.
- **Commodore 128**, [VICE x128](cores/c128-vice-x128/README.md): Full speed with at most 53 % of one processor core. "Restart" repaired.
- **Apple II**, [AppleWin](cores/apple2-applewin/README.md): 98 % speed in version 2 of our benchmark, 99 % in the easier version 1.
- **BBC Micro**, [b2](cores/bbc-b2/README.md): 100 % speed.
- **Commander X16**, [x16emu](cores/x16-x16emu/README.md): 98 % speed.
- **PICO-8**, [FAKE-08](cores/pico8-fake08/README.md): 99 % speed in version 2 of our benchmark, the usual core 76 %. Saved states bring the game back, which they never do in the usual core.
- **TIC-80**, [TIC-80](cores/tic80-tic80/README.md): Full speed on the handheld, 43 % of a processor core on average. By calculation the usual core needs 73 to 116 %. The gain is for games in Lua, Moonscript and Fennel.
- **WASM-4**, [WASM-4](cores/wasm4-wasm4/README.md): Full speed on the handheld, 14 % of a processor core on average. By calculation the original needs 87 % in the first scene, this one 14 %. One of 151 free games shows other pictures.
- **Pioneer LaserActive**, [Geargrafx](cores/laseractive-geargrafx/README.md): By calculation 86 % of a processor core instead of 233 % in one scene. **Not run on the handheld yet.**
- **V.Smile**, [veesem](cores/v-smile-veesem/README.md): By calculation 49 to 75 % of a processor core instead of 218 %. **Not run on the handheld yet.**
- **Philips P2000T**, [M2000](cores/p2000t-m2000/README.md): Full speed with at most 12 % of one processor core. Not faster than the original, but it calculates right: the original shows a wrong check number in our benchmark.
- **MicroW8**, [uw8](cores/microw8-uw8/README.md): Full speed with at most 74 % of one processor core in version 2 of our benchmark. By calculation the original is too heavy already in version 1.
- **Quake**, [TyrQuake](cores/quake-tyrquake/README.md): About 98 % speed. In the heaviest scene one processor core is still full. Uses two processor cores. No saved states. Starts in NextUI's own player, where the original stops at its start text.
- **Quake II**, [vitaQuakeII](cores/quake2-vitaquake2/README.md): About 97 % speed, not quite full speed yet. By calculation the original is far too heavy for the handheld. Uses three processor cores. No saved states, "Restart" does nothing. Starts in NextUI's own player, where the original crashes or stays black. Without the mission pack Zaero.
- **Doom**, [PrBoom](cores/doom-prboom/README.md): 94 % speed in version 2 of our benchmark, the usual core 65 %. Uses up to four processor cores. Saved states repaired.

<!-- usual -->
### Usual cores, not changed by us

- **PlayStation**, [PCSX ReARMed](cores/ps1-pcsx-rearmed/README.md): Full speed with at most 37 % of one processor core. The usual core, not changed by us.
- **Nintendo (NES)**, [FCEUmm](cores/nes-fceumm/README.md): Full speed with at most 22 % of one processor core. The usual core, not changed by us.
- **Game Boy and Game Boy Color**, [Gambatte](cores/gb-gambatte/README.md): Full speed with at most 29 % of one processor core. The usual core, not changed by us.
- **Genesis, Sega CD, 32X, Master System, Game Gear, SG-1000 and Sega Pico**, [PicoDrive](cores/sega-picodrive/README.md): Full speed with at most 47 % of one processor core. The usual core, not changed by us. **No commercial use.**
- **Arcade**, [FBNeo](cores/arcade-fbneo/README.md): Full speed with at most 51 % of one processor core. The usual core, not changed by us. **No commercial use.**
- **Neo Geo AES**, [Geolith](cores/neo-geo-geolith/README.md): Full speed with at most 77 % of one processor core. The usual core, not changed by us.
- **Atari 2600**, [Stella 2014](cores/atari2600-stella2014/README.md): Full speed with at most 22 % of one processor core. The usual core, not changed by us.
- **Commodore Amiga, CD32 and CDTV**, [PUAE 2021](cores/amiga-puae2021/README.md): 97 % speed with at most 97 % of one processor core. The usual core, not changed by us.
- **Commodore 64**, [VICE x64](cores/c64-vice-x64/README.md): Full speed with at most 37 % of one processor core. The usual core, not changed by us.
- **Atari 7800**, [ProSystem](cores/atari7800-prosystem/README.md): Full speed with at most 32 % of one processor core. The usual core, not changed by us.
- **TurboGrafx-16 and TurboGrafx-CD**, [Beetle PCE Fast](cores/turbografx-16-beetle-pce-fast/README.md): Full speed with at most 41 % of one processor core. The usual core, not changed by us.
- **ColecoVision**, [Gearcoleco](cores/colecovision-gearcoleco/README.md): Full speed with at most 29 % of one processor core. The usual core, not changed by us.
- **Intellivision**, [FreeIntv](cores/intellivision-freeintv/README.md): Full speed with at most 13 % of one processor core. The usual core, not changed by us.
- **MSX**, [blueMSX](cores/msx-bluemsx/README.md): Full speed with at most 24 % of one processor core. The usual core, not changed by us.
- **Atari 5200**, [a5200](cores/atari5200-a5200/README.md): Full speed with at most 14 % of one processor core. The usual core, not changed by us.
- **Vectrex**, [VecX](cores/vectrex-vecx/README.md): Right result page, the time wasn't noted with at most 19 % of one processor core. The usual core, not changed by us.
- **Odyssey 2 and Videopac+**, [O2EM](cores/odyssey2-o2em/README.md): Full speed with at most 19 % of one processor core. The usual core, not changed by us.
- **Channel F**, [FreeChaF](cores/channelf-freechaf/README.md): Full speed with at most 7 % of one processor core. The usual core, not changed by us.
- **Atari Lynx**, [Handy](cores/atari-lynx-handy/README.md): Full speed with at most 26 % of one processor core. The usual core, not changed by us.
- **Neo Geo Pocket and Neo Geo Pocket Color**, [RACE](cores/neo-geo-pocket-race/README.md): Full speed with at most 27 % of one processor core. The usual core, not changed by us.
- **WonderSwan and WonderSwan Color**, [Beetle WonderSwan](cores/wonderswan-beetle/README.md): 97 % speed with at most 42 % of one processor core. The usual core, not changed by us.
- **Virtual Boy**, [Beetle VB](cores/virtual-boy-beetle/README.md): Full speed with at most 49 % of one processor core. The usual core, not changed by us.
- **Pokemon mini**, [PokeMini](cores/pokemon-mini-pokemini/README.md): Full speed with at most 22 % of one processor core. The usual core, not changed by us.
- **Amstrad CPC**, [Caprice32](cores/cpc-caprice32/README.md): Full speed with at most 45 % of one processor core. The usual core, not changed by us.
- **Commodore VIC-20**, [VICE xvic](cores/vic20-vice-xvic/README.md): Full speed with at most 37 % of one processor core. The usual core, not changed by us.
- **Commodore Plus/4**, [VICE xplus4](cores/plus4-vice-xplus4/README.md): 97 % speed with at most 34 % of one processor core. The usual core, not changed by us.
- **Commodore PET**, [VICE xpet](cores/pet-vice-xpet/README.md): Full speed with at most 34 % of one processor core. The usual core, not changed by us.
- **SuperGrafx**, [Beetle SuperGrafx](cores/supergrafx-beetle/README.md): Full speed with at most 24 % of one processor core. The usual core, not changed by us.
- **Casio Loopy**, [Gloopy](cores/casio-loopy-gloopy/README.md): Full speed with at most 63 % of one processor core. The usual core, not changed by us.
- **Super Cassette Vision**, [EmuSCV](cores/super-cassette-vision-emuscv/README.md): Full speed with at most 16 % of one processor core. The usual core, not changed by us.
- **Playdia**, [PlaydiaEmu](cores/playdia-playdiaemu/README.md): Full speed with at most 12 % of one processor core. The usual core, not changed by us.
- **Arcadia 2001**, [AmiArcadia](cores/arcadia2001-amiarcadia/README.md): Full speed with at most 31 % of one processor core. The usual core, not changed by us. **No commercial use.**
- **GameTank**, [GameTank](cores/gametank-gametank/README.md): Full speed with at most 28 % of one processor core. The usual core, not changed by us.
- **CreatiVision and My Vision**, [JollyCV](cores/creativision-jollycv/README.md): 97 % speed with at most 36 % of one processor core. Two small repairs of ours, not faster.
- **DOS**, [DOSBox Pure](cores/dos-dosbox-pure/README.md): **Too slow:** 84 % speed with at most 29 % of one processor core. The usual core, not changed by us.
- **ZX Spectrum**, [Fuse](cores/spectrum-fuse/README.md): Full speed with at most 9 % of one processor core. The usual core, not changed by us.
- **Atari 8-bit computers**, [Atari800](cores/atari800-atari800/README.md): Full speed with at most 11 % of one processor core. The usual core, not changed by us.
- **Atari ST**, [hatariB](cores/atari-st-hatarib/README.md): 96 % speed with at most 57 % of one processor core. The usual core, not changed by us.
- **Macintosh**, [Mini vMac](cores/macintosh-minivmac/README.md): Full speed with at most 33 % of one processor core. The usual core, not changed by us.
- **ZX81**, [EightyOne](cores/zx81-eightyone/README.md): Full speed with at most 34 % of one processor core. The usual core, not changed by us.
- **NEC PC-98**, [Neko Project II kai](cores/pc98-np2kai/README.md): Full speed with at most 32 % of one processor core. The usual core, not changed by us. **No commercial use.**
- **NEC PC-88**, [QUASI88](cores/pc88-quasi88/README.md): Full speed with at most 14 % of one processor core. The usual core, not changed by us. **No commercial use.**
- **Sharp X68000**, [PX68k](cores/x68000-px68k/README.md): 6 % too fast in NextUI's player with at most 29 % of one processor core. The usual core, not changed by us. **No commercial use.**
- **Sharp X1**, [X Millennium](cores/x1-xmil/README.md): 96 % speed with at most 8 % of one processor core. The usual core, not changed by us.
- **Thomson MO and TO**, [Theodore](cores/thomson-theodore/README.md): Full speed with at most 14 % of one processor core. The usual core, not changed by us.
- **Elektronika BK-0010 and BK-0011M**, [bk](cores/bk0010-bk/README.md): Full speed with at most 12 % of one processor core. The usual core, not changed by us.
- **Galaksija**, [Galaksija](cores/galaksija-galaksija/README.md): Full speed with at most 15 % of one processor core. The usual core, not changed by us.
- **Game & Watch**, [gw-libretro](cores/game-and-watch-gw/README.md): Full speed with at most 52 % of one processor core. The usual core, not changed by us.
- **Palm**, [Mu](cores/palm-mu/README.md): Full speed with at most 20 % of one processor core. The usual core, not changed by us. **No commercial use.**
- **PocketStation**, [Pokket](cores/pocketstation-pokket/README.md): Full speed with at most 34 % of one processor core. The usual core, not changed by us.
- **Dreamcast VMU**, [VeMUlator](cores/dreamcast-vmu-vemulator/README.md): Full speed with at most 7 % of one processor core. The usual core, not changed by us.
- **Tamagotchi**, [TamaLIBretro](cores/tamagotchi-tamalibretro/README.md): Right result page, the time wasn't noted with at most 4 % of one processor core. The usual core, not changed by us.
- **Game.com**, [Cub Spiele.Com](cores/game-com-cubspielecom/README.md): Full speed with at most 59 % of one processor core. The usual core, not changed by us.
- **Watara Supervision**, [Potator](cores/supervision-potator/README.md): Full speed with at most 11 % of one processor core. The usual core, not changed by us.
- **Mega Duck**, [SameDuck](cores/mega-duck-sameduck/README.md): Full speed with at most 60 % of one processor core. The usual core, not changed by us.
- **ScummVM adventure games**, [ScummVM](cores/scummvm-scummvm/README.md): Full speed with 30 % of one processor core on average. The usual core, not changed by us.
- **Wolfenstein 3D**, [ECWolf](cores/wolf3d-ecwolf/README.md): Full speed with 63 % of one processor core on average. The usual core, not changed by us.
- **Flashback**, [REminiscence](cores/flashback-reminiscence/README.md): Full speed with 6 % of one processor core on average. The usual core, not changed by us.
- **LowRes NX**, [LowRes NX](cores/lowresnx-lowresnx/README.md): Full speed with 21 % of one processor core on average. The usual core, not changed by us.
- **CHIP-8, S-CHIP and XO-CHIP**, [JAXE](cores/chip8-jaxe/README.md): Full speed with 2 % of one processor core on average. The usual core, not changed by us.
- **Super A'can**, [Funacan](cores/super-acan-funacan/README.md): Full speed with at most 54 % of one processor core. One small change of ours, not faster.
<!-- /usual -->

## Measured on the RG35XX SP

Processor at 1512 MHz, our own system. "Load" is the load of one processor core.

| Core and benchmark | Original core | Our core |
|---|---|---|
| **PlayStation Portable, PPSSPP**<br>version 2 | score 995 in the easier version 1 | score **983**, 98 to 99 % speed<br>Load: up to 98 % |
| **Nintendo 64, Mupen64Plus-Next**<br>version 3 | score 442, 39 to 50 % speed (as the handheld had it before) | score **994**, 99 to 100 % speed<br>Load: up to 81 % |
| **Super Nintendo, Snes9x**<br>version 2 | 98 % speed, up to 70 % load (the usual core) | **full** speed<br>Load: up to 64 % |
| **Game Boy Advance, mGBA**<br>version 2 | full speed, up to 59 % load (the usual core) | **full** speed<br>Load: up to 55 % |
| **Dreamcast, Flycast**<br>version 2 | score 738, 19.8 to 25.2 of 30 pictures a second | score **989** of 1000, 29.2 to 30 of 30 pictures a second<br>Load: up to 88 % |
| **Neo Geo CD, NeoCD**<br>version 2 | not measured | **full** speed<br>Load: up to 27 % |
| **3DO, Opera**<br>version 1 | not measured | **99 %** speed<br>Load: up to 51 % |
| **Atari Jaguar, Virtual Jaguar**<br>version 2 | not measured | **99 %** speed<br>Load: up to 89 % |
| **Sega Saturn, YabaSanshiro**<br>version 1 | not measured | **67 %** speed, still too slow<br>Load: up to 82 % |
| **Philips P2000T, M2000**<br>version 2 | not measured | **full** speed<br>Load: up to 12 % |
| **NEC PC-FX, Beetle PC-FX**<br>version 2 | not measured | **98 %** speed<br>Load: up to 89 % |
| **Philips CD-i, CDi 2015**<br>version 1 | not measured | **98 %** speed<br>Load: up to 61 % |
| **Cassette Vision, PD777**<br>version 1 | not measured | **99 %** speed<br>Load: up to 21 % |
| **Arduboy, Arduous**<br>version 1 | not measured | **99 %** speed<br>Load: at most 22 % |
| **Uzebox, Uzem**<br>version 1 | not measured | **98 %** speed<br>Load: up to 47 % |
| **P/ECE, piece-emu**<br>version 2 | not measured | **99 %** speed<br>Load: up to 24 % |
| **Dingoo A320, DingooEmu**<br>version 2 | not measured | **99 %** speed<br>Load: up to 30 % |
| **Commodore 128, VICE x128**<br>version 2 | not measured | **99 %** speed<br>Load: up to 53 % |
| **Apple II, AppleWin**<br>version 2 | not measured | **98 %** speed<br>Load: at most 48 % |
| **BBC Micro, b2**<br>version 2 | not measured | **100 %** speed<br>Load: at most 56 % |
| **Commander X16, x16emu**<br>version 1 | not measured | **98 %** speed<br>Load: up to 79 % |
| **PICO-8, FAKE-08**<br>version 2 | 76 % speed (the usual core, an older version) | **99 %** speed<br>Load: up to 46 % |
| **MicroW8, uw8**<br>version 2 | not measured | **99 %** speed<br>Load: up to 74 % |
| **Quake, TyrQuake**<br>version 1 | not measured | **about 98 %** speed<br>Load: up to 99 % |
| **Quake II, vitaQuakeII**<br>version 1 | not measured | **about 97 %** speed<br>Load: up to 83 % |
| **Doom, PrBoom**<br>version 2 | 65 % speed (the usual core, an older version) | **94 %** speed<br>Load: up to 89 % |
| **TIC-80**<br>version 2 | not measured | **full** speed<br>Load: 43 % on average |
| **WASM-4**<br>version 1 | not measured | **full** speed<br>Load: 14 % on average |

<details>
<summary><b>Older versions of cores and benchmarks</b></summary>

| Core and benchmark | Original core | Our core |
|---|---|---|
| **PlayStation Portable, PPSSPP (version before)**<br>version 2 | score 995 in the easier version 1 | score **851**, 34.5 to 59.1 of 60 pictures a second<br>Load: 79 to 89 % |
| **Nintendo 64, Mupen64Plus-Next (first version)**<br>versions 1 and 2 (same scenes) | score 639, 18 to 20 pictures a second | score **993**, 29.7 of 30 pictures a second<br>Load: 52 to 75 % |
| **NEC PC-FX, Beetle PC-FX (version before)**<br>version 2 | not measured | **97 to 99 %** speed<br>Load: 57 to 95 % |
| **Commodore 128, VICE x128**<br>version 1 | full speed, up to 92 % load | **full** speed<br>Load: up to 53 % |
| **Apple II, AppleWin**<br>version 1 | not measured | **99 %** speed<br>Load: 53 to 55 % |
| **BBC Micro, b2**<br>version 1 | not measured | **100 %** speed<br>Load: 51 to 56 % |
| **Commander X16, x16emu (version before)**<br>version 1 | not measured | **97 to 100 %** speed<br>Load: 49 to 99 % |
| **MicroW8, uw8**<br>version 1 | not measured | **99 %** speed<br>Load: up to 33 % |

</details>

## Only calculated

With a model of the handheld's processor. The numbers are shares of one processor core at 1512 MHz, for the busiest core and without the graphics chip.
Above 100 % the handheld can't keep up. Only a run on the handheld shows if a game reaches full speed.

| Core and benchmark | Before | This version |
|---|---|---|
| **PlayStation Portable, PPSSPP**<br>version 2 | 86 to 99 % (without the new option, only WORLD) | 65 to 74 % |
| **Nintendo 64, Mupen64Plus-Next**<br>version 3 | 54 to 88 % (release 3) | 41 to 63 %, and 14 to 24 % of another core |
| **Super Nintendo, Snes9x**<br>version 2 | 26 to 74 % (the original core) | 26 to 58 % |
| **Game Boy Advance, mGBA**<br>version 2 | 30 to 54 % (the original core) | 24 to 40 % |
| **Game Boy Advance, gpSP**<br>version 2 | 29 to 35 %, slowest pictures 30 to 85 % (libretro's build without the translator) | 5 to 12 %, slowest pictures 6 to 12 % |
| **Neo Geo CD, NeoCD**<br>version 2 | 27 to 84 % (the usual core, at four places) | 20 to 23 % |
| **3DO, Opera**<br>version 1 | 32 to 74 %, slowest pictures 32 to 170 % | 29 to 52 %, slowest pictures 30 to 102 % |
| **Atari Jaguar, Virtual Jaguar**<br>version 2 | 68 to 107 % (version before) | 61 to 80 % |
| **NEC PC-FX, Beetle PC-FX**<br>version 2 | 74 to 92 %, slowest pictures 75 to 105 % (version before) | 61 to 83 %, slowest pictures 67 to 85 % |
| **Philips CD-i, CDi 2015**<br>version 1 | 149 to 152 % | 52 to 54 % |
| **Cassette Vision, PD777**<br>version 1 | 71 to 78 % | 15 to 16 % |
| **Uzebox, Uzem**<br>version 1 | 148 % | 34 % |
| **P/ECE, piece-emu**<br>version 2 | 118 % | 21 to 32 % |
| **Dingoo A320, DingooEmu**<br>version 1 | 58 to 88 %, slowest pictures 219 to 389 % (the original core, FLIGHT and RACE) | 11 to 15 %, slowest pictures 28 to 41 % |
| **Dingoo A320, DingooEmu**<br>version 2 | not calculated | 19 to 26 %, slowest picture 38 % |
| **Commodore 128, VICE x128**<br>version 1 | 80 to 82 % | 43 to 45 % |
| **Commodore 128, VICE x128**<br>version 2 | about 80 % | 45 %, slowest picture 55 % |
| **Commander X16, x16emu**<br>version 1 | 56 to 88 %, slowest pictures 58 to 111 % (version before) | 52 to 65 %, slowest pictures 54 to 83 % |
| **PICO-8, FAKE-08**<br>version 2 | 41 to 73 % (the original core, at three places) | 20 to 33 % |
| **TIC-80**<br>version 2 | 73 to 116 %, slowest pictures 84 to 140 % (the usual core) | 46 to 56 %, slowest pictures 50 to 67 % |
| **WASM-4**<br>version 1 | 87 % (the original core, FLIGHT) | 14 to 21 %, slowest picture 22 % |
| **Pioneer LaserActive, Geargrafx**<br>version 1 | 233 % (FLIGHT) | 86 % (FLIGHT), other scenes below 98 % |
| **V.Smile, veesem**<br>version 1 | 218 % (FLIGHT) | 49 to 70 %, slowest picture 75 % |
| **MicroW8, uw8**<br>version 1 | 86 to 108 % (the original core, in two scenes) | 18 to 35 % |
| **MicroW8, uw8**<br>version 2 | not calculated, too heavy | 43 to 74 %, slowest picture 94 % |
| **Quake, TyrQuake**<br>version 1 | 89 to 122 % (the original core), 78 to 106 % (version before), only FLIGHT and RACE | 50 to 78 % (only FLIGHT and RACE), and 33 to 46 % of another core |
| **Quake II, vitaQuakeII**<br>version 1 | 201 % (the original core), 91 to 96 % (version before), only FLIGHT | 64 to 68 % (only FLIGHT), and 17 to 31 % of two other cores |
| **Doom, PrBoom**<br>version 2 | 106 to 207 % (the original core), 71 to 107 % (version before), only FLIGHT and RACE | 53 to 85 % (only FLIGHT and RACE), and 7 to 18 % of three other cores |

<details>
<summary><b>Older numbers, about three times too low</b></summary>

They come from an older model. They only show how much less work a core has than the original one.

| Core and benchmark | Original core | Our first version |
|---|---|---|
| **NEC PC-FX, Beetle PC-FX**<br>version 1 | 87 to 100 % | 63 to 77 % |
| **Arduboy, Arduous**<br>version 1 | 78 to 161 % | 9 to 17 % |
| **Commander X16, x16emu**<br>version 1 | 143 to 266 % | 27 to 65 % |
| **Apple II, AppleWin**<br>version 1 | 44 % | 17 % |
| **BBC Micro, b2**<br>version 1 | 94 % | 38 to 43 % |
| **Atari Jaguar, Virtual Jaguar**<br>version 1 | 164 to 475 % | 58 to 72 % |

</details>

The Dreamcast core was measured in another way, see [its page](cores/dreamcast-flycast/README.md).

[<img src="cores/dreamcast-flycast/benchmark/fight-test.png" width="640" alt="Two pictures of the Fight Test, the test program for the Dreamcast core">](cores/dreamcast-flycast/README.md)

The Fight Test, our own test program for the Dreamcast core. It is not a game.
