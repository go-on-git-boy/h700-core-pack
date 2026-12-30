GameCube: Dolphin for the H700, release 1 (work in progress, too slow for full speed)
https://github.com/go-on-git-boy/h700-core-pack

dolphin_h700_libretro.so     copy to the folder of your RetroArch cores
dolphin_h700_libretro.info   copy to RetroArch's core info folder

Needs glibc 2.38 or newer and Dolphin's Sys folder. Read this first:
cores/gamecube-dolphin/README.md at the address above.

Tested on an RG35XX SP with our own system only.
No games and no BIOS files are included.

License: GNU GPL version 2 or later (LICENSE). Complete source: the original
https://github.com/libretro/dolphin at commit 28d9a231d98ebafd5f75bb5c5842bc2ac1796f55
plus cores/gamecube-dolphin/h700.patch, with the build script and recipe, at the address above.
