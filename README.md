# PurCore: the H700 core pack

**Total: 93 cores** (92 tested on an RG35XX SP, 1 on a PC only). 33 are sped up or repaired by us, 60 are the usual cores.

**Benchmarks run on the RG35XX SP: 194 of 295 (66 %)**, counting only those that reached their result page on the handheld ([list](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/blob/main/RG35XXSP.md)).

**[ZIP builder](https://go-on-git-boy.github.io/h700-core-pack/)**: pick the cores and [PurMark Emulation Benchmarks](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks) you want and get them in one ZIP.

Emulator cores made faster for handhelds with the **Allwinner H700** chip, such as the Anbernic RG35XX SP.
Each core is the original emulator plus our changes, with a script that builds it.

**More:** [results](RESULTS.md) · [scores](SCORES.md) · [license, BIOS and size of every core](CORE-INFO.md) · [PurMark Emulation Benchmarks](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks)

**PurCore** is the name of our builds. "mGBA, PurCore build" is the one from this pack; the mGBA that comes with your firmware is the standard one. The emulators and their credits are those of their makers. Each has a [short name](PURCORE.md), such as PGBA. [All downloads by short name](downloads/README.md).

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
| **PlayStation Portable**<br>[PPSP · PPSSPP](cores/psp-ppsspp/README.md) | – / 70 / **59** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-psp-ppsspp-3.zip) |
| **Nintendo 64**<br>[PN64 · Mupen64Plus-Next](cores/n64-mupen64plus-next/README.md) | 25+ᴴ / 74 / **66°** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-n64-mupen64plus-next-8.zip) |
| **Super Nintendo**<br>[PSFC · Snes9x](cores/snes-snes9x/README.md) | 79 / 83 / **82** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-snes-snes9x-1.zip)<br>no commercial use |
| **Game Boy Advance**, also Game Boy and Game Boy Color<br>[PGBA · mGBA](cores/gba-mgba/README.md) | 81 / 84 / **83°** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gba-mgba-4.zip) |
| **Dreamcast**<br>[PDC · Flycast](cores/dreamcast-flycast/README.md) | 34ᴴ / 58 / **58°** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dreamcast-flycast-3.zip) |
| **GameCube, work in progress (about 42 of 60 pictures a second)**<br>[PNGC · Dolphin](cores/gamecube-dolphin/README.md) | – / – / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gamecube-dolphin-1.zip) |
| **Neo Geo CD**<br>[PNEOCD · NeoCD](cores/neo-geo-cd-neocd/README.md) | 78 / 91 / **90** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-neo-geo-cd-neocd-1.zip)<br>no commercial use |
| **3DO**<br>[P3DO · Opera](cores/3do-opera/README.md) | 38 / 75 / **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-3do-opera-2.zip)<br>no commercial use |
| **Atari Jaguar**<br>[PJAGUAR · Virtual Jaguar](cores/jaguar-virtualjaguar/README.md) | 36 / 73 / **74** | [build it yourself](cores/jaguar-virtualjaguar/README.md) |
| **NEC PC-FX**<br>[PPCFX · Beetle PC-FX](cores/pcfx-beetle/README.md) | 42 / 73 / **69** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pcfx-beetle-2.zip) |
| **Sega Saturn, still too slow (67 % speed in version 1 of the benchmark)**<br>[PSATURN · YabaSanshiro](cores/saturn-yabasanshiro/README.md) | – / – / **40** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-saturn-yabasanshiro-1.zip) |
| **Philips CD-i**<br>[PCDI · CDi 2015](cores/cdi-mame2015/README.md) | 15 / 76 / **72** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-cdi-mame2015-1.zip)<br>no commercial use |
| **Cassette Vision**<br>[PCASSETTEVISION · PD777](cores/cassette-vision-pd777/README.md) | 60 / 83 / **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-cassette-vision-pd777-1.zip) |
| **Arduboy**<br>[PARDUBOY · Arduous](cores/arduboy-arduous/README.md) | 33 / 91 / **91** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-arduboy-arduous-1.zip) |
| **Uzebox**<br>[PUZEBOX · Uzem](cores/uzebox-uzem/README.md) | 35 / 86 / **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-uzebox-uzem-1.zip) |
| **P/ECE**<br>[PPIECE · piece-emu](cores/p-ece-piece-emu/README.md) | 34 / 81 / **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-p-ece-piece-emu-1.zip) |
| **Dingoo A320**<br>[PDINGOO · DingooEmu](cores/dingoo-a320-dingooemu/README.md) | 71 / 87 / **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dingoo-a320-dingooemu-1.zip) |
| **Commodore 128**<br>[PC128 · VICE x128](cores/c128-vice-x128/README.md) | 66 / 80 / **79** | [build it yourself](cores/c128-vice-x128/README.md) |
| **Apple II**<br>[PA2 · AppleWin](cores/apple2-applewin/README.md) | 72 / 88 / **79** | [build it yourself](cores/apple2-applewin/README.md) |
| **BBC Micro**<br>[PBBC · b2](cores/bbc-b2/README.md) | 65 / 76 / **74** | [build it yourself](cores/bbc-b2/README.md) |
| **Commander X16**<br>[PX16 · x16emu](cores/x16-x16emu/README.md) | 36 / 78 / **76** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-x16-x16emu-2.zip) |
| **Philips P2000T**<br>[PP2000T · M2000](cores/p2000t-m2000/README.md) | 80 / 85 / **84** | [build it yourself](cores/p2000t-m2000/README.md) |
| **PICO-8**<br>[PP8 · FAKE-08](cores/pico8-fake08/README.md) | 56 / 82 / **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pico8-fake08-2.zip) |
| **MicroW8**<br>[PUW8 · uw8](cores/microw8-uw8/README.md) | 65 / 77 / **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-microw8-uw8-1.zip) |
| **Quake**<br>[PQUAKE · TyrQuake](cores/quake-tyrquake/README.md) | 40 / 67 / **62** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake-tyrquake-2.zip) |
| **Quake II**<br>[PQUAKE2 · vitaQuakeII](cores/quake2-vitaquake2/README.md) | 11 / 61 / **56** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-quake2-vitaquake2-3.zip) |
| **Doom**<br>[PPRBOOM · PrBoom](cores/doom-prboom/README.md) | 31 / 58 / **65** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-doom-prboom-2.zip) |
| **TIC-80**<br>[PTIC80 · TIC-80](cores/tic80-tic80/README.md) | 57 / 77 / **69+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-tic80-tic80-1.zip) |
| **WASM-4**<br>[PWASM4 · WASM-4](cores/wasm4-wasm4/README.md) | 72 / 87 / **73+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-wasm4-wasm4-1.zip) |
| **Pioneer LaserActive**<br>[PLASER · Geargrafx](cores/laseractive-geargrafx/README.md) | 35 / 70 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-laseractive-geargrafx-1.zip) |
| **V.Smile**<br>[PVSMILE · veesem](cores/v-smile-veesem/README.md) | 25 / 77 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-v-smile-veesem-1.zip) |

<!-- usual -->
### Usual cores that ran on an RG35XX SP

**These are the usual cores, not changed by us** (only JollyCV has two small repairs, and Funacan one small change). They ran our benchmarks on the handheld, most of them at full speed. The [results](RESULTS.md) name the slow ones. If we make a faster one, it takes their place.

| System and core | Score | Get it |
|---|---|---|
| **PlayStation**<br>[PPS · PCSX ReARMed](cores/ps1-pcsx-rearmed/README.md) | **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-ps1-pcsx-rearmed-1.zip) |
| **Nintendo (NES)**<br>[PFC · FCEUmm](cores/nes-fceumm/README.md) | **86** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-nes-fceumm-1.zip) |
| **Game Boy and Game Boy Color**<br>[PGB · Gambatte](cores/gb-gambatte/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gb-gambatte-1.zip) |
| **Genesis, Sega CD, 32X, Master System, Game Gear, SG-1000 and Sega Pico**<br>[PMD · PicoDrive](cores/sega-picodrive/README.md) | **78** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-sega-picodrive-1.zip)<br>no commercial use |
| **Arcade**<br>[PFBN · FBNeo](cores/arcade-fbneo/README.md) | **79** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-arcade-fbneo-1.zip)<br>no commercial use |
| **Neo Geo AES**<br>[PAES · Geolith](cores/neo-geo-geolith/README.md) | **75** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-neo-geo-geolith-1.zip) |
| **Atari 2600**<br>[PA2600 · Stella 2014](cores/atari2600-stella2014/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari2600-stella2014-1.zip) |
| **Commodore Amiga, CD32 and CDTV**<br>[PPUAE · PUAE 2021](cores/amiga-puae2021/README.md) | **71** | [build it yourself](cores/amiga-puae2021/README.md) |
| **Commodore 64**<br>[PC64 · VICE x64](cores/c64-vice-x64/README.md) | **84** | [build it yourself](cores/c64-vice-x64/README.md) |
| **Atari 7800**<br>[PA7800 · ProSystem](cores/atari7800-prosystem/README.md) | **86** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari7800-prosystem-1.zip) |
| **TurboGrafx-16 and TurboGrafx-CD**<br>[PPCE · Beetle PCE Fast](cores/turbografx-16-beetle-pce-fast/README.md) | **84** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-turbografx-16-beetle-pce-fast-1.zip) |
| **ColecoVision**<br>[PCOLECO · Gearcoleco](cores/colecovision-gearcoleco/README.md) | **85** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-colecovision-gearcoleco-1.zip) |
| **Intellivision**<br>[PINTV · FreeIntv](cores/intellivision-freeintv/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-intellivision-freeintv-1.zip) |
| **MSX**<br>[PMSX · blueMSX](cores/msx-bluemsx/README.md) | **88** | [build it yourself](cores/msx-bluemsx/README.md) |
| **Atari 5200**<br>[PA5200 · a5200](cores/atari5200-a5200/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari5200-a5200-1.zip) |
| **Vectrex**<br>[PVEC · VecX](cores/vectrex-vecx/README.md) | **48+** | [build it yourself](cores/vectrex-vecx/README.md) |
| **Odyssey 2 and Videopac+**<br>[PODYSSEY · O2EM](cores/odyssey2-o2em/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-odyssey2-o2em-1.zip) |
| **Channel F**<br>[PCHANF · FreeChaF](cores/channelf-freechaf/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-channelf-freechaf-1.zip) |
| **Atari Lynx**<br>[PLYNX · Handy](cores/atari-lynx-handy/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari-lynx-handy-1.zip) |
| **Neo Geo Pocket and Neo Geo Pocket Color**<br>[PNGP · RACE](cores/neo-geo-pocket-race/README.md) | **87** | [build it yourself](cores/neo-geo-pocket-race/README.md) |
| **WonderSwan and WonderSwan Color**<br>[PWS · Beetle WonderSwan](cores/wonderswan-beetle/README.md) | **81** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-wonderswan-beetle-1.zip) |
| **Virtual Boy**<br>[PVB · Beetle VB](cores/virtual-boy-beetle/README.md) | **81** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-virtual-boy-beetle-1.zip) |
| **Pokemon mini**<br>[PPKM · PokeMini](cores/pokemon-mini-pokemini/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pokemon-mini-pokemini-1.zip) |
| **Amstrad CPC**<br>[PCPC · Caprice32](cores/cpc-caprice32/README.md) | **83** | [build it yourself](cores/cpc-caprice32/README.md) |
| **Commodore VIC-20**<br>[PVIC · VICE xvic](cores/vic20-vice-xvic/README.md) | **84** | [build it yourself](cores/vic20-vice-xvic/README.md) |
| **Commodore Plus/4**<br>[PPLUS4 · VICE xplus4](cores/plus4-vice-xplus4/README.md) | **82** | [build it yourself](cores/plus4-vice-xplus4/README.md) |
| **Commodore PET**<br>[PPET · VICE xpet](cores/pet-vice-xpet/README.md) | **86** | [build it yourself](cores/pet-vice-xpet/README.md) |
| **SuperGrafx**<br>[PSGFX · Beetle SuperGrafx](cores/supergrafx-beetle/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-supergrafx-beetle-1.zip) |
| **Casio Loopy**<br>[PLOOPY · Gloopy](cores/casio-loopy-gloopy/README.md) | **78** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-casio-loopy-gloopy-1.zip) |
| **Super Cassette Vision**<br>[PSCV · EmuSCV](cores/super-cassette-vision-emuscv/README.md) | **46+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-super-cassette-vision-emuscv-1.zip) |
| **Playdia**<br>[PPLAYDIA · PlaydiaEmu](cores/playdia-playdiaemu/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-playdia-playdiaemu-1.zip) |
| **Arcadia 2001**<br>[PARCADIA · AmiArcadia](cores/arcadia2001-amiarcadia/README.md) | **86** | [build it yourself](cores/arcadia2001-amiarcadia/README.md) |
| **GameTank**<br>[PGTANK · GameTank](cores/gametank-gametank/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gametank-gametank-1.zip) |
| **CreatiVision and My Vision**<br>[PCREATIVISION · JollyCV](cores/creativision-jollycv/README.md) | **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-creativision-jollycv-1.zip) |
| **DOS**, too slow (84 % speed)<br>[PDOS · DOSBox Pure](cores/dos-dosbox-pure/README.md) | **56** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dos-dosbox-pure-1.zip) |
| **ZX Spectrum**<br>[PZX · Fuse](cores/spectrum-fuse/README.md) | **89** | [build it yourself](cores/spectrum-fuse/README.md) |
| **Atari 8-bit computers**<br>[PA800 · Atari800](cores/atari800-atari800/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari800-atari800-1.zip) |
| **Atari ST**<br>[PST · hatariB](cores/atari-st-hatarib/README.md) | **76** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-atari-st-hatarib-1.zip) |
| **Macintosh**<br>[PMAC · Mini vMac](cores/macintosh-minivmac/README.md) | **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-macintosh-minivmac-1.zip) |
| **ZX81**<br>[PZX81 · EightyOne](cores/zx81-eightyone/README.md) | **87** | [build it yourself](cores/zx81-eightyone/README.md) |
| **NEC PC-98**<br>[PPC98 · Neko Project II kai](cores/pc98-np2kai/README.md) | **84** | [build it yourself](cores/pc98-np2kai/README.md) |
| **NEC PC-88**<br>[PPC88 · QUASI88](cores/pc88-quasi88/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pc88-quasi88-1.zip)<br>no commercial use |
| **Sharp X68000**, 6 % too fast<br>[PX68000 · PX68k](cores/x68000-px68k/README.md) | **85** | [build it yourself](cores/x68000-px68k/README.md) |
| **Sharp X1**<br>[PX1 · X Millennium](cores/x1-xmil/README.md) | **83** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-x1-xmil-1.zip) |
| **Thomson MO and TO**<br>[PTHOMSON · Theodore](cores/thomson-theodore/README.md) | **87** | [build it yourself](cores/thomson-theodore/README.md) |
| **Elektronika BK-0010 and BK-0011M**<br>[PBK · bk](cores/bk0010-bk/README.md) | **87** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-bk0010-bk-1.zip) |
| **Galaksija**<br>[PGALAKSIJA · Galaksija](cores/galaksija-galaksija/README.md) | **87** | [build it yourself](cores/galaksija-galaksija/README.md) |
| **Game & Watch**<br>[PGW · gw-libretro](cores/game-and-watch-gw/README.md) | **80** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-game-and-watch-gw-1.zip) |
| **Palm**<br>[PPALM · Mu](cores/palm-mu/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-palm-mu-1.zip)<br>no commercial use |
| **PocketStation**<br>[PPOCKSTN · Pokket](cores/pocketstation-pokket/README.md) | **86** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-pocketstation-pokket-1.zip) |
| **Dreamcast VMU**<br>[PVMU · VeMUlator](cores/dreamcast-vmu-vemulator/README.md) | **88** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-dreamcast-vmu-vemulator-1.zip) |
| **Tamagotchi**<br>[PTAMA · TamaLIBretro](cores/tamagotchi-tamalibretro/README.md) | **50+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-tamagotchi-tamalibretro-1.zip) |
| **Game.com**<br>[PGAMECOM · Cub Spiele.Com](cores/game-com-cubspielecom/README.md) | **77** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-game-com-cubspielecom-1.zip) |
| **Watara Supervision**<br>[PSV · Potator](cores/supervision-potator/README.md) | **89** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-supervision-potator-1.zip) |
| **Mega Duck**<br>[PMDUCK · SameDuck](cores/mega-duck-sameduck/README.md) | **79** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-mega-duck-sameduck-1.zip) |
| **ScummVM adventure games**<br>[PSCUMMVM · ScummVM](cores/scummvm-scummvm/README.md) | **72+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-scummvm-scummvm-1.zip) |
| **Wolfenstein 3D**<br>[PWOLF3D · ECWolf](cores/wolf3d-ecwolf/README.md) | **69+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-wolf3d-ecwolf-1.zip) |
| **Flashback**<br>[PFLASHBACK · REminiscence](cores/flashback-reminiscence/README.md) | **74+** | [build it yourself](cores/flashback-reminiscence/README.md) |
| **LowRes NX**<br>[PLOWRESNX · LowRes NX](cores/lowresnx-lowresnx/README.md) | **71+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-lowresnx-lowresnx-1.zip) |
| **CHIP-8, S-CHIP and XO-CHIP**<br>[PCHIP8 · JAXE](cores/chip8-jaxe/README.md) | **75+** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-chip8-jaxe-1.zip) |
| **Super A'can**<br>[PACAN · Funacan](cores/super-acan-funacan/README.md) | **79** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-super-acan-funacan-1.zip) |
<!-- /usual -->

**Not in this pack, though they ran on the handheld:** MAME, which ran our benchmarks of about 70 other systems. 17 of them were too slow. Our [list of tested benchmarks](https://github.com/go-on-git-boy/PurMark-Emulation-Benchmarks/blob/main/RG35XXSP.md) has every one of them.
Its file has 321 MB, too much for this place, so get it [from libretro](https://buildbot.libretro.com/nightly/linux/aarch64/latest/). And DraStic for the Nintendo DS, which isn't free software.

### Tested on a PC only

A whole run on a computer. These haven't run on the handheld yet.

| System and core | Score | Get it |
|---|---|---|
| **Game Boy Advance**<br>[PGBA gpSP](cores/gba-gpsp/README.md) | 77 / 85 / **–** | [download](https://github.com/go-on-git-boy/h700-core-pack/raw/main/downloads/h700-gba-gpsp-1.zip) |

<!-- baseline -->
## Baseline: the stock cores on the RG35XX SP

The unchanged stock core of a core we changed, run on the same handheld with the same benchmark as ours. Only the newest ("PurMark") benchmarks count. 7 of 7 are measured.

| Core | Stock core | Ours |
|---|---|---|
| [PlayStation Portable: PPSSPP](cores/psp-ppsspp/README.md) | 880 of 1000 ‡ | 978 of 1000 ‡ |
| [Nintendo 64: Mupen64Plus-Next](cores/n64-mupen64plus-next/README.md) | 272 of 1000 § | 695 of 1000 with Run Ahead on, 626 without § |
| [Super Nintendo: Snes9x](cores/snes-snes9x/README.md) | full speed, 56 % of one core, NextUI's build † | full speed, 46 % of one core † |
| [Game Boy Advance: mGBA](cores/gba-mgba/README.md) | full speed, 61 % of one core † | full speed, 48 % of one core † |
| [Game Boy Advance: gpSP](cores/gba-gpsp/README.md) | full speed, 12 % of one core † (the build that comes with NextUI) | not run yet |
| [Dreamcast: Flycast](cores/dreamcast-flycast/README.md) | 806 of 1000 ‡ | 993 of 1000 ‡ |
| [Sega Saturn: YabaSanshiro](cores/saturn-yabasanshiro/README.md) | about 28 % speed † | about 34 % speed † |

† = run with performance mode on (processor fixed at 1512 MHz).
‡ = run in the night of 2026-12-27 to 28.
§ = run in the night of 2026-12-28 to 29.

**No baseline yet**, because these systems have no PurMark benchmark: [Neo Geo CD: NeoCD](cores/neo-geo-cd-neocd/README.md), [3DO: Opera](cores/3do-opera/README.md), [Atari Jaguar: Virtual Jaguar](cores/jaguar-virtualjaguar/README.md), [NEC PC-FX: Beetle PC-FX](cores/pcfx-beetle/README.md), [Philips CD-i: CDi 2015](cores/cdi-mame2015/README.md), [Cassette Vision: PD777](cores/cassette-vision-pd777/README.md), [Arduboy: Arduous](cores/arduboy-arduous/README.md), [Uzebox: Uzem](cores/uzebox-uzem/README.md), [P/ECE: piece-emu](cores/p-ece-piece-emu/README.md), [Dingoo A320: DingooEmu](cores/dingoo-a320-dingooemu/README.md), [Commodore 128: VICE x128](cores/c128-vice-x128/README.md), [Apple II: AppleWin](cores/apple2-applewin/README.md), [BBC Micro: b2](cores/bbc-b2/README.md), [Commander X16: x16emu](cores/x16-x16emu/README.md), [Philips P2000T: M2000](cores/p2000t-m2000/README.md), [PICO-8: FAKE-08](cores/pico8-fake08/README.md), [MicroW8: uw8](cores/microw8-uw8/README.md), [Quake: TyrQuake](cores/quake-tyrquake/README.md), [Quake II: vitaQuakeII](cores/quake2-vitaquake2/README.md), [Doom: PrBoom](cores/doom-prboom/README.md), [TIC-80: TIC-80](cores/tic80-tic80/README.md), [WASM-4: WASM-4](cores/wasm4-wasm4/README.md), [Pioneer LaserActive: Geargrafx](cores/laseractive-geargrafx/README.md), [V.Smile: veesem](cores/v-smile-veesem/README.md), [Super A'can: Funacan, the usual core](cores/super-acan-funacan/README.md).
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

- **Tested:** our own system, made of [BaseOS 2](https://github.com/pvaibhav/BaseOS/tree/feature/mainline-kernel) and a changed NextUI (not released). Handheld logs show Linux 7.3.1-baseos2+, Panfrost G31, and Mesa 26.2.5 GLES through GBM/EGL. GameCube starts through the glibc-2.39 loader and `minarch.elf`. The installed PNGC core stays `Roms/.card2/.emulators/cores/dolphin_libretro.so`. Automated runs use the NextUI pak and the BusyBox runner in `cores/gamecube-dolphin/nextui/`. The card's GameCube pak is `Emus/h700/NGC.pak`.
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
