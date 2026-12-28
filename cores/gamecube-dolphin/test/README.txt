GAMECUBE CORE, VERSION 3 (for one run on the RG35XX SP)

Not tested on the handheld yet. Every gain below is a count from a computer, not a measured speed.

WHAT IS IN HERE
  dolphin_libretro.so   the new core, 64-bit ARM, same compiler as trial 2, without the Vulkan part (not used here)
  h700.patch            the changes as source, against Dolphin's libretro version (commit 28d9a231)
  since-trial-2.patch   only what is new since trial 2
  build.sh              builds the core from the original source and h700.patch
  LICENSE, THIRD-PARTY-LICENSES.txt   GPL-2.0-or-later, and the parts by others
  SHA256SUMS            check sums

HOW TO INSTALL
  1. Keep the core that is there: rename Roms/.card2/.emulators/cores/dolphin_libretro.so
     to dolphin_libretro.trial2.so.
  2. Copy the new dolphin_libretro.so into the same folder. Nothing else changes.
  3. To go back, delete the new one and rename the old one back.

WHAT CHANGED SINCE TRIAL 2
  Same picture, on by default:
  - dolphin_fast_pixel_math = enabled
    The colors are calculated in a way that suits this graphics chip, with the same result.
    The scene's pixel program needs 4.0 cycles instead of 8.0 (counted by the chip's own compiler).
  - dolphin_fewer_picture_loads = enabled
    The chip no longer fetches old pictures that it paints over anyway.
    Per frame at the start of FLIGHT: 2.6 MB fetched instead of 26, 13 MB written instead of 28.
  Changes the picture, OFF by default:
  - dolphin_rough_pixel_math = enabled
    No rounding between the steps. 1.7 cycles instead of 4.0. Most colors are off by a little, mostly less than 10 of 255 steps.
  - dolphin_reduced_resolution = 75 or 50
    Draws 480x396 or 320x264 instead of 640x528. Softer picture, 56 % or 25 % of the pixels.

THE RUN: ONE CHANGE AT A TIME
  Game: GameCube Benchmark. Set options in the pak's default.cfg (or minarch.cfg), then start fresh.
  Trial 2 took 38 s for FLIGHT, 36 for RACE, 40 for CROWD, 37 for BATTLE. Full speed is 10.5 s each.

  In this order. Runs A and B are the ones that matter, C and D only follow if B is clearly faster than A.

  Run  Options                                                  Why
  A    none (new core as it is)                                 the real gain with the same picture
  B    dolphin_rough_pixel_math = enabled and
       dolphin_reduced_resolution = 50                          the fastest this core can get here
  C    dolphin_reduced_resolution = 75                          the softest change of the picture
  D    dolphin_rough_pixel_math = enabled                       same resolution, slightly other colors
  Not needed: runs that change only the older settings. They brought no gain with trial 2.

  Write down for each run: seconds per scene, how busy the graphics chip is (pixels and corners),
  how busy the processor is, and the check number.
  - The check number must be 09408C3B in every run.
  - Take a picture at the same moment of FLIGHT in every run. The choice is made from these.
  - Near second 33 of 38 in FLIGHT a pale plane passes the left edge. The original core draws it too.
  - If B is not faster than A, the pixels are not what holds it back, and more work on them is useless.
    Then the processor's and the chip's load in run B say where to look next.

TESTED ON A COMPUTER
  The whole benchmark, with the handheld's kind of driver features: right check number in the
  default setting and with rough pixel math. Default: 64 of 65 pictures identical to the original
  core, 5 pixels differ in the other one. Half resolution with rough pixel math ran right to the end too.

SETTINGS THAT ARE RIGHT ALREADY (leave them)
  dolphin_shader_compilation_mode = synchronous, dolphin_efb_to_texture = enabled,
  dolphin_xfb_to_texture_enable = enabled, dolphin_fast_depth_calculation = enabled,
  dolphin_efb_access_enable = disabled, dolphin_fast_texture_sampling = enabled,
  dolphin_disable_copy_filter = enabled, dolphin_efb_emulate_format_changes = disabled,
  dolphin_efb_scale = 1.
  Only two others could still help, and both change what is seen:
  dolphin_disable_fog = enabled (no fog) and dolphin_vi_skip = enabled (skips pictures).

WHAT IS UNKNOWN
  - The speed on the handheld.
  - Real games. Only the benchmark was tried.
  - A finished picture can now be shown a moment later, when the game is in the middle of drawing
    the next one. That is meant, and shouldn't be visible.
