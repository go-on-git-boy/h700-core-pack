#!/bin/sh
# The handheld's GameCube pak is Emus/h700/NGC.pak, not GC.pak.
# This file is kept only so an older copy instruction still starts minarch
# the same way the firmware does. Prefer nextui/NGC.pak/launch.sh.

set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec sh "$HERE/../NGC.pak/launch.sh" "$@"
