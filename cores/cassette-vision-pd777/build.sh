#!/bin/bash
# Builds pd777_libretro.so for the H700. Needs git and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/cassette-vision-pd777
fetch "$SRC" https://github.com/W88DodPECuThLOl/PD777 27a1daa83987c7c46431f7a2a790cb5fb2d8ebd7 "$PWD/cores/cassette-vision-pd777/h700.patch"
(cd "$SRC/source/libretro" && "$TC/c++" -shared -fPIC -O3 -std=c++20 -fno-strict-aliasing -flto -fvisibility=hidden -DNDEBUG -D__LIBRETRO__ -w \
	-I. -I../core -Ilibretro-common/include libretro.cpp LibretroPD777.cpp cat/catAudio.cpp \
	../core/{Decoder,Disassembler,KeyStatus,PD777,PD777Config,PD777Graphics,rom,romSetup,Stack}.cpp -o "$SRC/pd777_libretro.so")
finish "$SRC/pd777_libretro.so" "$PWD/out/pd777_libretro.so"
