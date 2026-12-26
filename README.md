# H700 core pack

**Total: 92 cores** (89 tested on an RG35XX SP, 3 on a PC only). 32 are sped up or repaired by us, 60 are the usual cores.

**Benchmarks run on the RG35XX SP: 189 of 295 (64 %)**, counting only those that reached their result page on the handheld ([list](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/blob/main/RG35XXSP.md)).

**[ZIP builder](https://go-on-git-boy.github.io/h700-core-pack/)**: pick the cores and [PurMark Emulation Benchmarks](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks) you want and get them in one ZIP.

Emulator cores made faster for handhelds with the **Allwinner H700** chip, such as the Anbernic RG35XX SP.
Each core is the original emulator plus our changes, with a script that builds it.

**More:** [results](RESULTS.md) · [scores](SCORES.md) · [license, BIOS and size of every core](CORE-INFO.md) · [PurMark Emulation Benchmarks](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks)

## Cores

<!-- scores -->
**[Score](SCORES.md)** out of 100: the original core on a PC / with our changes on a PC / **with our changes on the RG35XX SP**.

On a PC the average of 27 cores went from 51 to 79. The best one of these on the handheld is the Arduboy core with 91. A usual core only has the score from the handheld. "–": no number yet, "+": at least, "ᴴ": the original was only measured on the handheld.
<!-- /scores -->

Tap a core's name for its page, with what is better, how to install it and what isn't tested. **No games and no BIOS files are included.**

### Tested on an RG35XX SP

Measured from start to end on the handheld.

| System and core | Score | Get it |
|---|---|---|
| **PlayStation Portable**<br>[PPSSPP](cores/psp-ppsspp/README.md) | – / 70 / **59** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-psp-ppsspp-3.zip) |
| **Nintendo 64**<br>[Mupen64Plus-Next](cores/n64-mupen64plus-next/README.md) | 25+ᴴ / 74 / **66** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-n64-mupen64plus-next-5.zip) |
| **Super Nintendo**<br>[Snes9x](cores/snes-snes9x/README.md) | 79 / 83 / **82** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-snes-snes9x-1.zip)<br>no commercial use |
| **Game Boy Advance**, also Game Boy and Game Boy Color<br>[mGBA](cores/gba-mgba/README.md) | 81 / 84 / **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gba-mgba-1.zip) |
| **Dreamcast**<br>[Flycast](cores/dreamcast-flycast/README.md) | 34ᴴ / 58 / **58** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dreamcast-flycast-2.zip) |
| **Neo Geo CD**<br>[NeoCD](cores/neo-geo-cd-neocd/README.md) | 78 / 91 / **90** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-neo-geo-cd-neocd-1.zip)<br>no commercial use |
| **3DO**<br>[Opera](cores/3do-opera/README.md) | 38 / 75 / **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-3do-opera-2.zip)<br>no commercial use |
| **Atari Jaguar**<br>[Virtual Jaguar](cores/jaguar-virtualjaguar/README.md) | 36 / 73 / **74** | [build it yourself](cores/jaguar-virtualjaguar/README.md) |
| **NEC PC-FX**<br>[Beetle PC-FX](cores/pcfx-beetle/README.md) | 42 / 73 / **69** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pcfx-beetle-2.zip) |
| **Sega Saturn, still too slow (67 % speed)**<br>[YabaSanshiro](cores/saturn-yabasanshiro/README.md) | – / – / **40** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-saturn-yabasanshiro-1.zip) |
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
| **Philips P2000T**<br>[M2000](cores/p2000t-m2000/README.md) | 80 / 85 / **84** | [build it yourself](cores/p2000t-m2000/README.md) |
| **PICO-8**<br>[FAKE-08](cores/pico8-fake08/README.md) | 56 / 82 / **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pico8-fake08-2.zip) |
| **MicroW8**<br>[uw8](cores/microw8-uw8/README.md) | 65 / 77 / **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-microw8-uw8-1.zip) |
| **Quake**<br>[TyrQuake](cores/quake-tyrquake/README.md) | 40 / 67 / **62** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake-tyrquake-2.zip) |
| **Quake II**<br>[vitaQuakeII](cores/quake2-vitaquake2/README.md) | 11 / 61 / **53** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake2-vitaquake2-3.zip) |
| **Doom**<br>[PrBoom](cores/doom-prboom/README.md) | 31 / 58 / **65** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-doom-prboom-2.zip) |
| **TIC-80**<br>[TIC-80](cores/tic80-tic80/README.md) | 57 / 77 / **69+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-tic80-tic80-1.zip) |
| **WASM-4**<br>[WASM-4](cores/wasm4-wasm4/README.md) | 72 / 87 / **73+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-wasm4-wasm4-1.zip) |

<!-- usual -->
### Usual cores that ran on an RG35XX SP

**These are the usual cores, not changed by us** (only JollyCV has two small repairs, and Funacan one small change). They ran our benchmarks on the handheld, most of them at full speed. The [results](RESULTS.md) name the slow ones. If we make a faster one, it takes their place.

| System and core | Score | Get it |
|---|---|---|
| **PlayStation**<br>[PCSX ReARMed](cores/ps1-pcsx-rearmed/README.md) | **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-ps1-pcsx-rearmed-1.zip) |
| **Nintendo (NES)**<br>[FCEUmm](cores/nes-fceumm/README.md) | **86** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-nes-fceumm-1.zip) |
| **Game Boy and Game Boy Color**<br>[Gambatte](cores/gb-gambatte/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gb-gambatte-1.zip) |
| **Genesis, Sega CD, 32X, Master System, Game Gear, SG-1000 and Sega Pico**<br>[PicoDrive](cores/sega-picodrive/README.md) | **78** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-sega-picodrive-1.zip)<br>no commercial use |
| **Arcade**<br>[FBNeo](cores/arcade-fbneo/README.md) | **79** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-arcade-fbneo-1.zip)<br>no commercial use |
| **Neo Geo AES**<br>[Geolith](cores/neo-geo-geolith/README.md) | **75** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-neo-geo-geolith-1.zip) |
| **Atari 2600**<br>[Stella 2014](cores/atari2600-stella2014/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari2600-stella2014-1.zip) |
| **Commodore Amiga, CD32 and CDTV**<br>[PUAE 2021](cores/amiga-puae2021/README.md) | **71** | [build it yourself](cores/amiga-puae2021/README.md) |
| **Commodore 64**<br>[VICE x64](cores/c64-vice-x64/README.md) | **84** | [build it yourself](cores/c64-vice-x64/README.md) |
| **Atari 7800**<br>[ProSystem](cores/atari7800-prosystem/README.md) | **86** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari7800-prosystem-1.zip) |
| **TurboGrafx-16 and TurboGrafx-CD**<br>[Beetle PCE Fast](cores/turbografx-16-beetle-pce-fast/README.md) | **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-turbografx-16-beetle-pce-fast-1.zip) |
| **ColecoVision**<br>[Gearcoleco](cores/colecovision-gearcoleco/README.md) | **85** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-colecovision-gearcoleco-1.zip) |
| **Intellivision**<br>[FreeIntv](cores/intellivision-freeintv/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-intellivision-freeintv-1.zip) |
| **MSX**<br>[blueMSX](cores/msx-bluemsx/README.md) | **86** | [build it yourself](cores/msx-bluemsx/README.md) |
| **Atari 5200**<br>[a5200](cores/atari5200-a5200/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari5200-a5200-1.zip) |
| **Vectrex**<br>[VecX](cores/vectrex-vecx/README.md) | **48+** | [build it yourself](cores/vectrex-vecx/README.md) |
| **Odyssey 2 and Videopac+**<br>[O2EM](cores/odyssey2-o2em/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-odyssey2-o2em-1.zip) |
| **Channel F**<br>[FreeChaF](cores/channelf-freechaf/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-channelf-freechaf-1.zip) |
| **Atari Lynx**<br>[Handy](cores/atari-lynx-handy/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari-lynx-handy-1.zip) |
| **Neo Geo Pocket and Neo Geo Pocket Color**<br>[RACE](cores/neo-geo-pocket-race/README.md) | **87** | [build it yourself](cores/neo-geo-pocket-race/README.md) |
| **WonderSwan and WonderSwan Color**<br>[Beetle WonderSwan](cores/wonderswan-beetle/README.md) | **81** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-wonderswan-beetle-1.zip) |
| **Virtual Boy**<br>[Beetle VB](cores/virtual-boy-beetle/README.md) | **81** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-virtual-boy-beetle-1.zip) |
| **Pokemon mini**<br>[PokeMini](cores/pokemon-mini-pokemini/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pokemon-mini-pokemini-1.zip) |
| **Amstrad CPC**<br>[Caprice32](cores/cpc-caprice32/README.md) | **83** | [build it yourself](cores/cpc-caprice32/README.md) |
| **Commodore VIC-20**<br>[VICE xvic](cores/vic20-vice-xvic/README.md) | **84** | [build it yourself](cores/vic20-vice-xvic/README.md) |
| **Commodore Plus/4**<br>[VICE xplus4](cores/plus4-vice-xplus4/README.md) | **82** | [build it yourself](cores/plus4-vice-xplus4/README.md) |
| **Commodore PET**<br>[VICE xpet](cores/pet-vice-xpet/README.md) | **86** | [build it yourself](cores/pet-vice-xpet/README.md) |
| **SuperGrafx**<br>[Beetle SuperGrafx](cores/supergrafx-beetle/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-supergrafx-beetle-1.zip) |
| **Casio Loopy**<br>[Gloopy](cores/casio-loopy-gloopy/README.md) | **78** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-casio-loopy-gloopy-1.zip) |
| **Super Cassette Vision**<br>[EmuSCV](cores/super-cassette-vision-emuscv/README.md) | **46+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-super-cassette-vision-emuscv-1.zip) |
| **Playdia**<br>[PlaydiaEmu](cores/playdia-playdiaemu/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-playdia-playdiaemu-1.zip) |
| **Arcadia 2001**<br>[AmiArcadia](cores/arcadia2001-amiarcadia/README.md) | **86** | [build it yourself](cores/arcadia2001-amiarcadia/README.md) |
| **GameTank**<br>[GameTank](cores/gametank-gametank/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gametank-gametank-1.zip) |
| **CreatiVision and My Vision**<br>[JollyCV](cores/creativision-jollycv/README.md) | **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-creativision-jollycv-1.zip) |
| **DOS**, too slow (84 % speed)<br>[DOSBox Pure](cores/dos-dosbox-pure/README.md) | **56** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dos-dosbox-pure-1.zip) |
| **ZX Spectrum**<br>[Fuse](cores/spectrum-fuse/README.md) | **89** | [build it yourself](cores/spectrum-fuse/README.md) |
| **Atari 8-bit computers**<br>[Atari800](cores/atari800-atari800/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari800-atari800-1.zip) |
| **Atari ST**<br>[hatariB](cores/atari-st-hatarib/README.md) | **76** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari-st-hatarib-1.zip) |
| **Macintosh**<br>[Mini vMac](cores/macintosh-minivmac/README.md) | **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-macintosh-minivmac-1.zip) |
| **ZX81**<br>[EightyOne](cores/zx81-eightyone/README.md) | **87** | [build it yourself](cores/zx81-eightyone/README.md) |
| **NEC PC-98**<br>[Neko Project II kai](cores/pc98-np2kai/README.md) | **84** | [build it yourself](cores/pc98-np2kai/README.md) |
| **NEC PC-88**<br>[QUASI88](cores/pc88-quasi88/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pc88-quasi88-1.zip)<br>no commercial use |
| **Sharp X68000**, 6 % too fast<br>[PX68k](cores/x68000-px68k/README.md) | **85** | [build it yourself](cores/x68000-px68k/README.md) |
| **Sharp X1**, too slow (93 % speed)<br>[X Millennium](cores/x1-xmil/README.md) | **75** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-x1-xmil-1.zip) |
| **Thomson MO and TO**<br>[Theodore](cores/thomson-theodore/README.md) | **85** | [build it yourself](cores/thomson-theodore/README.md) |
| **Elektronika BK-0010 and BK-0011M**<br>[bk](cores/bk0010-bk/README.md) | **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-bk0010-bk-1.zip) |
| **Galaksija**<br>[Galaksija](cores/galaksija-galaksija/README.md) | **87** | [build it yourself](cores/galaksija-galaksija/README.md) |
| **Game & Watch**<br>[gw-libretro](cores/game-and-watch-gw/README.md) | **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-game-and-watch-gw-1.zip) |
| **Palm**<br>[Mu](cores/palm-mu/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-palm-mu-1.zip)<br>no commercial use |
| **PocketStation**<br>[Pokket](cores/pocketstation-pokket/README.md) | **86** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pocketstation-pokket-1.zip) |
| **Dreamcast VMU**, too slow (91 % speed)<br>[VeMUlator](cores/dreamcast-vmu-vemulator/README.md) | **74** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dreamcast-vmu-vemulator-1.zip) |
| **Tamagotchi**<br>[TamaLIBretro](cores/tamagotchi-tamalibretro/README.md) | **50+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-tamagotchi-tamalibretro-1.zip) |
| **Game.com**<br>[Cub Spiele.Com](cores/game-com-cubspielecom/README.md) | **77** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-game-com-cubspielecom-1.zip) |
| **Watara Supervision**<br>[Potator](cores/supervision-potator/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-supervision-potator-1.zip) |
| **Mega Duck**<br>[SameDuck](cores/mega-duck-sameduck/README.md) | **79** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-mega-duck-sameduck-1.zip) |
| **ScummVM adventure games**<br>[ScummVM](cores/scummvm-scummvm/README.md) | **72+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-scummvm-scummvm-1.zip) |
| **Wolfenstein 3D**<br>[ECWolf](cores/wolf3d-ecwolf/README.md) | **69+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-wolf3d-ecwolf-1.zip) |
| **Flashback**<br>[REminiscence](cores/flashback-reminiscence/README.md) | **74+** | [build it yourself](cores/flashback-reminiscence/README.md) |
| **LowRes NX**<br>[LowRes NX](cores/lowresnx-lowresnx/README.md) | **71+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-lowresnx-lowresnx-1.zip) |
| **CHIP-8, S-CHIP and XO-CHIP**<br>[JAXE](cores/chip8-jaxe/README.md) | **75+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-chip8-jaxe-1.zip) |
| **Super A'can**<br>[Funacan](cores/super-acan-funacan/README.md) | **79** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-super-acan-funacan-1.zip) |
<!-- /usual -->

**Not in this pack, though they ran on the handheld:** MAME, which ran our benchmarks of about 70 other systems. 17 of them were too slow. Our [list of tested benchmarks](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/blob/main/RG35XXSP.md) has every one of them.
Its file has 321 MB, too much for this place, so get it [from libretro](https://buildbot.libretro.com/nightly/linux/aarch64/latest/). And DraStic for the Nintendo DS, which isn't free software.

### Tested on a PC only

A whole run on a computer. These haven't run on the handheld yet.

| System and core | Score | Get it |
|---|---|---|
| **Game Boy Advance**<br>[gpSP](cores/gba-gpsp/README.md) | 77 / 85 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gba-gpsp-1.zip) |
| **Pioneer LaserActive**<br>[Geargrafx](cores/laseractive-geargrafx/README.md) | 35 / 70 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-laseractive-geargrafx-1.zip) |
| **V.Smile**<br>[veesem](cores/v-smile-veesem/README.md) | 25 / 77 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-v-smile-veesem-1.zip) |

<!-- baseline -->
## Baseline: the stock cores on the RG35XX SP

For reference, the unchanged stock core of every core we changed will be run on the same handheld with the same benchmark. Until then it says "not run yet". 0 of 32 have been measured with the current benchmarks.

| Core | Stock core |
|---|---|
| [PlayStation Portable: PPSSPP](cores/psp-ppsspp/README.md) | not run yet |
| [Nintendo 64: Mupen64Plus-Next](cores/n64-mupen64plus-next/README.md) | older test (benchmark version 3): 442 of 1000, ours 994 |
| [Super Nintendo: Snes9x](cores/snes-snes9x/README.md) | older test (version 2): 98 % speed, ours 99 % |
| [Game Boy Advance: mGBA](cores/gba-mgba/README.md) | not run yet |
| [Dreamcast: Flycast](cores/dreamcast-flycast/README.md) | older test (version 2): 738 of 1000, ours 982 |
| [Neo Geo CD: NeoCD](cores/neo-geo-cd-neocd/README.md) | not run yet |
| [3DO: Opera](cores/3do-opera/README.md) | not run yet |
| [Atari Jaguar: Virtual Jaguar](cores/jaguar-virtualjaguar/README.md) | not run yet |
| [NEC PC-FX: Beetle PC-FX](cores/pcfx-beetle/README.md) | not run yet |
| [Sega Saturn: YabaSanshiro](cores/saturn-yabasanshiro/README.md) | not run yet |
| [Philips CD-i: CDi 2015](cores/cdi-mame2015/README.md) | not run yet |
| [Cassette Vision: PD777](cores/cassette-vision-pd777/README.md) | not run yet |
| [Arduboy: Arduous](cores/arduboy-arduous/README.md) | not run yet |
| [Uzebox: Uzem](cores/uzebox-uzem/README.md) | not run yet |
| [P/ECE: piece-emu](cores/p-ece-piece-emu/README.md) | not run yet |
| [Dingoo A320: DingooEmu](cores/dingoo-a320-dingooemu/README.md) | not run yet |
| [Commodore 128: VICE x128](cores/c128-vice-x128/README.md) | not run yet |
| [Apple II: AppleWin](cores/apple2-applewin/README.md) | not run yet |
| [BBC Micro: b2](cores/bbc-b2/README.md) | not run yet |
| [Commander X16: x16emu](cores/x16-x16emu/README.md) | not run yet |
| [Philips P2000T: M2000](cores/p2000t-m2000/README.md) | not run yet |
| [PICO-8: FAKE-08](cores/pico8-fake08/README.md) | older test (version 2): 76 % speed, ours 99 % |
| [MicroW8: uw8](cores/microw8-uw8/README.md) | not run yet |
| [Quake: TyrQuake](cores/quake-tyrquake/README.md) | not run yet |
| [Quake II: vitaQuakeII](cores/quake2-vitaquake2/README.md) | not run yet |
| [Doom: PrBoom](cores/doom-prboom/README.md) | older test (version 2): 65 % speed, ours 94 % |
| [TIC-80: TIC-80](cores/tic80-tic80/README.md) | not run yet |
| [WASM-4: WASM-4](cores/wasm4-wasm4/README.md) | not run yet |
| [Game Boy Advance: gpSP](cores/gba-gpsp/README.md) | not run yet |
| [Pioneer LaserActive: Geargrafx](cores/laseractive-geargrafx/README.md) | not run yet |
| [V.Smile: veesem](cores/v-smile-veesem/README.md) | not run yet |
| [Super A'can: Funacan, the usual core](cores/super-acan-funacan/README.md) | not run yet |

<!-- /baseline -->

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
- **NextUI for H700:** its own player can't run Dreamcast, Nintendo 64, PSP and Saturn. [minarch-gl](https://github.com/zhangmq/minarch-gl) adds the first three. Not tested yet.

The speed can differ, because most firmwares use another graphics driver than ours. If you try one, please [open an issue](../../issues)
with the handheld, the firmware and how it runs.

<details>
<summary><b>What a core needs</b></summary>

They are ordinary 64-bit libretro cores. They need glibc 2.27 or newer and, for Dreamcast, Nintendo 64, PSP and Saturn, OpenGL ES 3 through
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
permission. **The cores marked "no commercial use" may not be bundled with anything that is sold.** The rules for every part are in [LICENSES.md](LICENSES.md).

This project isn't connected to Anbernic, Allwinner, Sega, Nintendo, Sony, NEC, Apple, Acorn, Atari, Commodore, Philips, SNK, Lexaloffle, or the makers of the firmwares and emulators named here.
