#!/bin/bash
# Builds cdi2015_libretro.so for the H700. Needs git, make, python3 and python3-venv.
cd "$(dirname "$0")/../.."
. scripts/toolchain.sh
SRC=$WORK/cdi-mame2015
if [ -d source ]; then # the download with the complete source: the changes are already in it
	rm -rf "$SRC"; cp -r source "$SRC"
else
	fetch "$SRC" https://github.com/libretro/mame2015-libretro 7adbf440d5f554097f58f8c6ebb673adc4320a31 "$PWD/cores/cdi-mame2015/h700.patch"
fi
FIRST="-include $PWD/cores/cdi-mame2015/libcxx_first.h" # MAME forbids realloc in a way that the compiler's C++ library doesn't like, so that library comes first
# the makefile compiles some C files as C++ with "-x c++"
printf '#!/bin/bash\ncase " $* " in *" -x c++ "*) exec "%s/plain-c++" "$@";; *) exec "%s/plain-cc" "$@";; esac\n' "$TC" "$TC" > "$WORK/cdi-cc"; chmod +x "$WORK/cdi-cc"
export SOURCE_DATE_EPOCH=1798000000 # the date in the version text, so that every build gives the same file
make -C "$SRC" -j"$(nproc)" SUBTARGET=cdi GIT_VERSION='" 7adbf440d5-h700-1"' platform=unix UNAME="Linux aarch64" FORCE_DRC_C_BACKEND=1 AR="$TC/ar" \
	CXX="$TC/plain-c++ $FIRST" REALCC="$WORK/cdi-cc $FIRST" > "$WORK/cdi-mame2015.log" 2>&1 || { grep -a -m5 -A5 "error" "$WORK/cdi-mame2015.log"; exit 1; }
finish "$SRC/cdi2015_libretro.so" "$PWD/out/cdi2015_libretro.so"
