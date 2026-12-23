# Cross compiler for all cores: Zig 0.13.0 (clang 18), aarch64 Linux, glibc 2.27 or newer, Cortex-A53.
# Sourced by the build scripts. Sets TC (a folder with cc, c++, ar, ranlib and a CMake toolchain file).
set -e
WORK=${WORK:-$PWD/build}
mkdir -p "$WORK"; WORK=$(cd "$WORK" && pwd)
TC=$WORK/toolchain
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [ ! -x "$TC/cc" ]; then
	mkdir -p "$TC/include"
	python3 -m venv "$TC/venv"
	"$TC/venv/bin/pip" install -q ziglang==0.13.0
	ZIG="$TC/venv/bin/python -m ziglang"
	FLAGS="-target aarch64-linux-gnu.2.27 -mcpu=cortex_a53 -fno-sanitize=undefined -isystem $TC/include -ffile-prefix-map=$WORK/="
	printf '#!/bin/sh\nexec %s cc %s "$@"\n' "$ZIG" "$FLAGS" > "$TC/cc"
	printf '#!/bin/sh\nexec %s c++ %s "$@"\n' "$ZIG" "$FLAGS" > "$TC/c++"
	printf '#!/bin/sh\nexec %s ar "$@"\n' "$ZIG" > "$TC/ar"
	printf '#!/bin/sh\nexec %s ranlib "$@"\n' "$ZIG" > "$TC/ranlib"
	chmod +x "$TC/cc" "$TC/c++" "$TC/ar" "$TC/ranlib"
	# The OpenGL ES headers are the same for every processor (Debian/Ubuntu: libgles-dev, libegl-dev)
	for d in GLES2 GLES3 EGL KHR; do cp -r "/usr/include/$d" "$TC/include/"; done
	cat > "$TC/toolchain.cmake" <<-T
	set(CMAKE_SYSTEM_NAME Linux)
	set(CMAKE_SYSTEM_PROCESSOR aarch64)
	set(CMAKE_C_COMPILER $TC/cc)
	set(CMAKE_CXX_COMPILER $TC/c++)
	set(CMAKE_ASM_COMPILER $TC/cc)
	set(CMAKE_AR $TC/ar)
	set(CMAKE_RANLIB $TC/ranlib)
	set(CMAKE_FIND_ROOT_PATH $TC)
	set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
	set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
	set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
	T
	"$TC/cc" -O2 -fPIC -c "$HERE/dso.c" -o "$TC/dso.o"
fi

# fetch FOLDER REPOSITORY COMMIT PATCH: a clean copy of the upstream source with our changes
fetch() {
	[ -d "$1/.git" ] || git clone -q "$2" "$1"
	git -C "$1" checkout -q -f "$3"
	git -C "$1" clean -q -fdx -e core/deps
	git -C "$1" apply "$4"
}

# finish LIBRARY OUTPUT: strips, and checks what a core needs from the system
finish() {
	mkdir -p "$(dirname "$2")"
	"$TC/venv/bin/python" -m ziglang objcopy --strip-all "$1" "$2" 2>/dev/null || aarch64-linux-gnu-strip -s -o "$2" "$1"
	need=$(readelf -d "$2" | sed -n 's/.*NEEDED.*\[\(.*\)\]/\1/p' | tr '\n' ' ')
	glibc=$(readelf -V "$2" | grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -1)
	echo "$2: needs $need, $glibc"
	case "$need" in *mali*|*EGL*|*GLES*) echo "must not be linked to a graphics driver" >&2; exit 1;; esac
	[ "$(printf '%s\nGLIBC_2.27\n' "$glibc" | sort -V | tail -1)" = GLIBC_2.27 ] || { echo "needs a too new glibc" >&2; exit 1; }
	! grep -aqE '/(home|root|tmp/(fc|w))/' "$2" || { echo "has paths of the build computer in it" >&2; exit 1; }
}
