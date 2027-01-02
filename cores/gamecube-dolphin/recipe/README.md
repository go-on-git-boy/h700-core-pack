# How core 3eb97237 was built (GameCube, h700-core-pack)

Built from the source of h700-core-pack commit f9dcbb4 (h700.patch on Dolphin 28d9a231d98ebafd5f75bb5c5842bc2ac1796f55).
GCC 13.3.0 (aarch64-linux-gnu, Ubuntu 24.04), link-time optimisation, -mcpu=cortex-a53, recorded profile.

## Final build
    W=$PWD bash pgo.sh b-clean "-fprofile-use=$W/gcda-clean -fprofile-partial-training -fprofile-correction -Wno-missing-profile -Wno-coverage-mismatch" 4

## The profile (gcda-clean.tar.gz)
Recorded once, from the source of 3fbd754 (the core that became 035f1ebb), and reused for every core since; files
changed after that are built partly without it. The .gcda file names hold the build folder (/home/user/work/b-clean):
with another folder, rename them or record anew.

To record: the same pgo.sh with "-fprofile-generate=$W/gcda-clean" (as written in our notes; that command line itself
was not saved), then run under QEMU with host_pgo.c (it calls __gcov_exit; set GCOV_OFF and REF_OFF to the addresses
of __gcov_exit and retro_run from `nm`, CORE to the core). Programs, each with the pictures the run had:

| program (devkitPro GameCube examples, and our PurMark) | pictures |
|---|---|
| audio_modplay, graphics_fb_pageflip, graphics_gx_acube, graphics_gx_gxSprites, graphics_gx_texturetest, graphics_gx_triangle | 250 each |
| GameCube PurMark | 2119 |

Core options: dolphin_main_cpu_thread=enabled, dolphin_osd_enabled=disabled, dolphin_pal60=enabled,
dolphin_sound_thread=disabled. The extra options of those runs were not recorded (PurMark most likely with
dolphin_run_ahead, going by its printed rate). NOVIDEO=1.

A rebuild is not promised to be bit for bit the same as 3eb97237.

## On the RG
3eb97237: saves made by it resumed without the purple flash, 3 of 3. No speed or check-number run was reported to us
for 3eb97237 itself. The nearest: 43b665f5 (same profile, fewer fixes) 41.96 and 41.99 new pictures/s on PurMark,
longest gap about 210 ms. Those two rates are from that older test build, not from the current downloadable build.
d06449bf (one fix before) ended PurMark with check DF72F8B4 and 60 FPS game speed.

## Fresh profile

`PNGC_PGO=generate ./build.sh` builds with `-fprofile-generate` and GCC 13.3, `-mcpu=cortex-a53`, LTO.
Collect `.gcda` on the handheld with `recipe/pgo_device.sh`, including PurMark and any PART DOLs.
`PNGC_PGO=use PNGC_PROFILE_DIR=... ./build.sh` links with `-fprofile-use`, `-fprofile-partial-training`
and `-Wno-missing-profile`. The existing `gcda-clean.tar.gz` profile and a non-PGO build stay as comparison targets.
A dummy or partial profile is enough to prove the use build compiles. No new handheld profile is claimed here.
