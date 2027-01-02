# PNGC experimental Vulkan backend

This is optional. The GLES core, `build.sh`, and the normal download stay as they are.
Nothing here is a new handheld measurement. The device facts below are from the user's
own logs dated 2027-01-01, stored for this task. They override earlier guesses.

Primary route: **Mesa PanVK on panfrost DRM**.
Secondary route, detected only: **mali_kbase**, then malisx2 if that ICD is installed.
If the frontend gives a Vulkan context, that path is used. If it gives only GLES, the Vulkan core renders with its own Vulkan device and presents into the GLES framebuffer. The first choice is a dma-buf export imported with `EGL_EXT_image_dma_buf_import`. If that fails, the core reads the image back and uploads it. If Vulkan itself cannot start, the core falls back to GLES and logs why. `frontend-vulkan.patch` stays optional.

## Device log, 2027-01-01

These lines were read from `info.txt`, `kernel-now.txt`, `NGC.txt`, and `failed-start-1-dmesg`.

| Fact | Where |
|---|---|
| `Linux version 7.3.1-baseos2+`, built with `aarch64-linux-gnu-gcc (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0` | `kernel-now.txt` |
| Machine model `BaseOS RG35XX SP` | same |
| `panfrost 1800000.gpu: mali-g31 id 0x7093`, `shader_present=0x1`, `[drm] Initialized panfrost 1.6.0 for 1800000.gpu on minor 0` | `kernel-now.txt` |
| `sun4i-drm display-engine` initialized on minor 1 | same |
| Boot also registers `simple-framebuffer` as `fb0`, 640x480 | same. The running frontend maps GBM, not a mali fbdev library. |
| `failed-start-1-dmesg` is an earlier kernel `#2` from 2026-12-24 and shows the same panfrost G31 lines | that file |
| Mapped GLES libraries: `/usr/lib/aarch64-linux-gnu/libEGL.so.1.0.0`, `libGLESv2.so.2.0.0`, `libgbm.so.1.0.0`, `libgallium-26.2.5.so`, `libdrm.so.2`, `/usr/lib/gbm/dri_gbm.so`, `/usr/lib/aarch64-linux-gnu/libz.so.1` | `NGC.txt` |
| SDL2 mapped from `/tmp/sw/libSDL2-2.0.so.0` | `NGC.txt` |
| Frontend process: `/mnt/SDCARD/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1 --argv0 minarch.elf --library-path /mnt/SDCARD/.userdata/shared/runtime/glibc-2.39:/mnt/SDCARD/.system/h700/lib:/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu /mnt/SDCARD/.system/h700/bin/minarch.elf` | `info.txt` |
| Dolphin core mapped from `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so` | `NGC.txt`. That file is the PNGC H700 core. The name is intentional. |
| GameCube pak folder `/mnt/sdcard/Emus/h700/NGC.pak` | `info.txt` |
| DRM framebuffer dump: XR24 640x480, pitch 2560, dma-buf attached to `1800000.gpu` | `info.txt` |
| No `libvulkan` and no Vulkan ICD path appears in `info.txt` | search of that file |
| Core wait lines in this log include 40.0, 40.7, 41.9, and 43.7 pictures/s, run ahead 1, game thread busy 84-89%, waiting for drawing 12-17%, main thread busy about 60%, in drawing loop about 80% | `NGC.txt`. Later lines in the same file also show other rates. Those are the core's own log, not a new run by this change. |

The GLES path on this image is Mesa Panfrost through GBM/EGL, under the glibc 2.39 runtime.

## ROCKNIX H700 reference

ROCKNIX is a reference only. Nothing from its branding is used. The findings below come from source and from the 20270101 H700 image. They are not a measurement of this handheld.

Source inspected:

- https://github.com/ROCKNIX/distribution at `next` commit `9392e1c88e0a5aef6196df2b6f575ff2abf6b359`
- Release commit `0f82e3b75516929617ddad662a79aedc5481f292`, tag `20270101`. The H700 Vulkan options and the Mesa version match `next`.
- Release asset `ROCKNIX-H700.aarch64-20270101.tar`, SHA-256 `94f5ac0084026e6fe8ee7895d3d2d76a5483c0efd6120a7515c3d36f0f436fd9`, matching the published `.sha256` file. The `SYSTEM` file inside is a squashfs.

| Fact | Source |
|---|---|
| H700 sets `MALI_FAMILY="bifrost-g31"`, `GRAPHIC_DRIVERS="mali panfrost"`, `VULKAN_SUPPORT="yes"`, `VULKAN="vulkan-loader"`, `TARGET_CPU="cortex-a53"` | `projects/ROCKNIX/devices/H700/options` |
| When `GRAPHIC_DRIVERS` contains `panfrost`, Mesa gets Gallium `panfrost` and `VULKAN_DRIVERS_MESA` gets `panfrost` | `config/graphic` |
| Mesa package version is 26.2.4, SHA-256 `89d4c3bf09fac8968f4198d00a6328e5e0df02f18d4b17b8eedc6b1a5773ae6b` | `projects/ROCKNIX/packages/graphics/mesa/package.mk` |
| Target Mesa uses `-Dvulkan-drivers=` from `VULKAN_DRIVERS_MESA` when Vulkan is enabled. Panfrost also sets `-Dmesa-clc=system -Dprecomp-compiler=system` | same file |
| The Mesa patches in that package are freedreno, WSI, and rotation patches. No PanVK or Bifrost patch is in that directory | `projects/ROCKNIX/packages/graphics/mesa/patches` |
| H700 panfrost mode writes `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1` and `DISABLE_WSI_LAYER=1`. The comment says panfrost mode unlocks experimental panvk | image file `usr/lib/autostart/quirks/platforms/H700/090-ui_service`, same text as the source quirk |
| H700 also sets `MESA_EXTENSION_OVERRIDE` to disable GL copy-image extensions, because Panfrost on G31 has no hardware blitter for tiled copies | image quirk `006-panfrost`. This is a GLES quirk. It is not applied to the PNGC GLES launch. |
| Vulkan loader package is 1.4.359, SHA-256 `c40f7d49496f1561a9a7147da783cff34bfdc8d242dd4134e05bff59d1b7bf79` | `packages/graphics/vulkan/vulkan-loader/package.mk` |
| The image ships `/usr/lib/libvulkan.so.1.4.359`, `/usr/lib/libvulkan_panfrost.so`, and `/usr/share/vulkan/icd.d/panfrost_icd.aarch64.json` | squashfs listing |
| That ICD JSON has `file_format_version` `1.0.1`, `library_path` `/usr/lib/libvulkan_panfrost.so`, `library_arch` `64`, `api_version` `1.4.354` | extracted JSON |
| The image also ships a Mali ICD, `mali.json`, `api_version` `1.3.276`, library `libMaliVulkan.so.1`. `gpudriver` masks one ICD or the other | extracted JSON and `gpudriver` |
| `libgallium-26.2.4.so` contains the string `Mesa 26.2.4` | extracted library |
| The image ships `VK_LAYER_window_system_integration`. Its disable environment is `DISABLE_WSI_LAYER=1` | extracted layer JSON |
| H700 kernel config has `CONFIG_DRM_PANFROST=m`. The default `gpudriver` setting is `libmali` | `devices/H700/linux/linux.aarch64.conf` and `gpudriver` |
| H700 is not in the emulator list that adds `dolphin-lr` or `dolphin-sa` | `projects/ROCKNIX/packages/virtual/emulators/package.mk` |
| The image contains `dolphin_libretro.info` and no `dolphin_libretro.so`, and no standalone Dolphin binary | squashfs listing |
| The `dolphin-lr` recipe, used on other devices, sets `-DENABLE_VULKAN=ON` when Vulkan is supported. It has no H700 patch directory | `projects/ROCKNIX/packages/emulators/libretro/dolphin-lr/package.mk` |
| The pinned PNGC Dolphin libretro renderer option defaults to `Hardware` | Dolphin `Options.cpp` at the pinned commit |
| The `dolphin-sa` recipe sets `GRENDERER=Vulkan` when Vulkan is supported. H700 does not build that package | `dolphin-sa/package.mk` |
| RetroArch is configured with `--enable-vulkan --enable-vulkan_display` when Vulkan is supported. The H700 `retroarch.cfg` sets `video_driver = "glcore"` | RetroArch package and the extracted H700 config. The extracted RetroArch binary contains Vulkan strings. |

The user's card is different from that ROCKNIX image. The device log shows panfrost loaded, Mesa 26.2.5 Gallium, and no Vulkan loader or ICD. The primary route stays isolated Mesa 26.2.5 PanVK. The system Mesa libraries are not replaced, and the default GPU driver is not switched to libmali.

### G31 PanVK notes that ROCKNIX itself does not ship

The ROCKNIX tree and the 20270101 image do not contain these Mesa patches. They are in the earlier combined patch from Darrel-954/rocknix-h700-mali:

https://github.com/Darrel-954/rocknix-h700-mali/blob/main/patches/0001-H700-use-the-Mali-blob-GPU-stack.patch

That repository is GPL-2.0. The three Mesa patches were copied unchanged into `vulkan/mesa-patches/`. See `vulkan/mesa-patches/NOTICE`.

- `0001` makes the subgroup size 4 on v7 cores that have `BIFROST_LIMITED_CLPER`. Mesa 26.2.5 `bifrost_get_quirks()` returns that quirk for G31. Unpatched `pan_subgroup_size(7)` returns 8. The device log id `0x7093` becomes Mesa gpu id `0x70930000`, which is quirk key `0x70`.
- `0002` treats an indexed draw with `indexCount == 0` as a null job.
- `0004` spreads the index min/max search across the grid.

All three applied to Mesa 26.2.5. `build-panvk.sh` applies them before the PanVK build. Whether they change behavior on this G31 is untested.

Adopted from this reference:

- Keep `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1`.
- Set `DISABLE_WSI_LAYER=1` in the isolated launch environment. This card's log showed no WSI layer. The flag matches ROCKNIX panfrost mode and does nothing when the layer is absent.
- Write the ICD manifest the way Mesa and the ROCKNIX image do: `api_version` `1.4.354`. The device API reported by Mesa 26.2.5 for v7 remains 1.0.
- Apply the three G31 Mesa patches to the isolated PanVK build only.

Left unchanged:

- Mesa pin stays 26.2.5, to match the card. ROCKNIX ships 26.2.4.
- The isolated loader stays vulkan-sdk-1.4.357.0, with XCB, Xlib, and Wayland WSI off. The frontend plan reads frames back onto minarch's existing GBM path. ROCKNIX builds loader 1.4.359 with Wayland WSI because that image uses a Wayland compositor.
- The default core stays GLES `dolphin_libretro.so`. ROCKNIX H700 does not ship a Dolphin core, and the PNGC libretro renderer default is `Hardware`.
- The GLES copy-image override is recorded and not applied.

## Mesa PanVK pin

The device ships Mesa 26.2.5. PanVK is built from that same release.

| Fact | Source |
|---|---|
| Mesa 26.2.5 tarball SHA-256 `794b3d1729075dae7ebd47c7283b7ca0cdb5dec668f7f11cc0a5d82f6138a0a5` | https://docs.mesa3d.org/relnotes/26.2.5.html |
| Mesa 26.2.5 `panvk_physical_device.c` refuses arch 7 unless `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER` is set | Mesa 26.2.5 source |
| Mesa 26.2.5 `get_api_version()` returns Vulkan 1.0 when `PAN_ARCH < 10` | `panvk_vX_physical_device.c` at tag mesa-26.2.5. Mesa 26.2.8 still returns 1.0 for that case. |
| Mesa 26.2.5 PanVK enables `EXT_headless_surface` and `KHR_display` | `panvk_instance.c` at that tag |
| Mesa 26.2.5 needs meson >= 1.4 | `meson.build` |
| Mesa 26.3.0 later advertised Vulkan 1.3 on panvk v6/v7 | https://docs.mesa3d.org/relnotes/26.3.0.html. That release is newer than the Mesa on this device, so it is not the pin. |
| Dolphin's pinned Vulkan context can run as Vulkan 1.0. Subgroup operations are queried only when the device reports 1.1 or newer. | Dolphin `VulkanContext.cpp` at the pinned commit |

Whether this G31 actually creates a PanVK device is untested. The source says the driver stays hidden until `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1`.

Public BaseOS `feature/mainline-kernel` at `2186792` builds Mesa 26.2.5 with `-Dvulkan-drivers=[]`. That matches the device log: Gallium 26.2.5 is present, and no Vulkan ICD was listed. The public tree is not the user's private firmware repo. The device log is the authority for this card.

## Still assumed

- The private NextUI source is unpublished. The log shows which libraries the running minarch mapped. It does not show the minarch source.
- `frontend-vulkan.patch` is written against public LoveRetro/NextUI `b6ec134` and must be rebased onto the private minarch.
- Public minarch still lacks GLES `get_proc_address`. The device ran the GLES Dolphin core, so the private minarch supplies a GLES context. Those callbacks were not in the log.
- A dual-boot card might still start an older BaseOS with `mali_kbase`. The probe records that. It is not the route in these logs.

## Isolated prefix

The card install keeps the same tree as the build prefix:

```
.userdata/shared/pngc-panvk/lib/libvulkan_panfrost.so
.userdata/shared/pngc-panvk/lib/libvulkan.so.1
.userdata/shared/pngc-panvk/share/vulkan/icd.d/panfrost_icd.aarch64.json
.userdata/shared/pngc-panvk/env.sh
.userdata/shared/pngc-panvk/BUILD.txt
```

The ICD `library_path` is `../../../lib/libvulkan_panfrost.so`, relative to that JSON file. `api_version` is `1.4.354`, the value Mesa 26.2.5 writes into its own panfrost ICD manifest. That manifest version is not the device API. Mesa 26.2.5 `get_api_version()` still returns Vulkan 1.0 for Bifrost v7. `env.sh` sets `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1` and `DISABLE_WSI_LAYER=1`, and points `VK_DRIVER_FILES` and `VK_ICD_FILENAMES` at that JSON.

Launch starts minarch with the same glibc 2.39 loader as the device log. `--library-path` is:

```
.userdata/shared/runtime/glibc-2.39
.userdata/shared/pngc-panvk/lib
/mnt/SDCARD/.system/h700/lib
/usr/lib
/usr/lib/aarch64-linux-gnu
/lib/aarch64-linux-gnu
```

glibc 2.39 stays first. The isolated loader is next, because this image has no system `libvulkan`. System Mesa GLES stays on the rest of that path. `--uninstall` removes only `.userdata/shared/pngc-panvk`.

## Cross build on this machine

`vulkan/build-panvk.sh` finished and staged an aarch64 prefix, after the three G31 patches. That prefix has not been loaded on the handheld.

| Item | Result |
|---|---|
| Mesa | 26.2.5, tarball SHA-256 `794b3d1729075dae7ebd47c7283b7ca0cdb5dec668f7f11cc0a5d82f6138a0a5`, plus the three patches in `vulkan/mesa-patches/` |
| Compiler | `aarch64-linux-gnu-gcc (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0`, the same compiler string as `kernel-now.txt` |
| Cross libc | Ubuntu GLIBC 2.39-0ubuntu8 |
| `libvulkan_panfrost.so` | highest `GLIBC_2.38`. SHA-256 `885f0354c6f91aa318e5752cafaecfcea20ef3083ca44347025d9641e69bc758` |
| `libvulkan.so.1` | highest `GLIBC_2.38`. SHA-256 `a0e0dd231e0bc8fffe05c65e1901e4682f2cc84bd0abdb163f2732b7fae66ecf` |
| ICD | `api_version` `1.4.354` |
| Gallium | not rebuilt. The device already maps `libgallium-26.2.5.so` |

`GLIBC_2.38` is below the device runtime 2.39. That is an ABI check of the cross build, not a device run.

## Which core file is selected

This build ships two files. The GLES core keeps the name and path from the device log.

| Role | File | How it is selected |
|---|---|---|
| Default GLES core | `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so` | Existing `Emus/h700/NGC.pak`. `build.sh` still writes `dolphin_libretro.so`. |
| Optional Vulkan core | `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_vulkan_libretro.so` | Separate file. `vulkan/install-core.sh` copies it beside the GLES core and installs `Emus/h700/NGCVK.pak`. |

`dolphin_gfx_backend` exists only inside the Vulkan build. Its default is still `gles`. The `NGCVK.pak` launcher writes `dolphin_gfx_backend = vulkan` into `.userdata/h700/<tag>-dolphin_vulkan/minarch.cfg` before starting that file. Public NextUI takes `<tag>` from the ROM folder, and takes the core name from the `.so` file, so the Vulkan config directory is separate from `NGC-dolphin`.

The GLES core has no `dolphin_gfx_backend` option. Setting that option does not change `dolphin_libretro.so`. `NGC.pak` is not edited. Uninstall removes only `dolphin_vulkan_libretro.so` and `NGCVK.pak`.

Public NextUI opens an Emus pak from the ROM folder tag. A GameCube folder tagged `NGC` keeps launching `NGC.pak`. `NGCVK.pak` is the separate entry: open it with a ROM path, or use a ROM folder tagged `NGCVK`. That private minarch detail is assumed from public NextUI; the device log shows `NGC.pak` and the GLES core path, not the pak launcher source.

## What was built

- `build-vulkan.sh`: applies `h700.patch`, `benchmark.patch`, `opt.patch`, then `pngc-vulkan.patch`. Output `dolphin_vulkan_libretro.so`. The GLES output name stays `dolphin_libretro.so`. `build.sh` applies the same first three patches and does not apply `pngc-vulkan.patch`.
- Core option `dolphin_gfx_backend` = `gles` (default), `vulkan`, or `auto`, only in the Vulkan build. Vulkan is used only if the probe finds a hardware device and the frontend accepts Vulkan negotiation. Otherwise that build falls back to GLES.
- `vulkan/build-panvk.sh`: cross-builds Mesa 26.2.5 PanVK and the Vulkan loader for glibc 2.39, after the three G31 patches in `vulkan/mesa-patches/`. Gallium is not rebuilt. System Mesa is not replaced.
- `vulkan/install_panvk.sh`: installs that prefix at `.userdata/shared/pngc-panvk`, writes the ICD, sets the G31 gate, and `--uninstall` removes only that folder.
- Launch scripts start minarch through the same glibc 2.39 loader and library path as the device log, and add the isolated PanVK prefix. Fallback looks up the GLES core at `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so`.
- `vulkan/install-core.sh`: copies `dolphin_vulkan_libretro.so` beside that GLES core and installs `NGCVK.pak`. It refuses to write `dolphin_libretro.so`.
- `vulkan/vk_probe.sh`: kernel, panfrost, `/dev/dri/renderD*`, Mesa library, glibc runtime, ICD, core path.
- `vulkan/frontend-vulkan.patch`: minarch opens the panfrost render node and a GBM device, gives the core a headless Vulkan surface, and reads frames back so minarch can present through its existing GBM/EGL path. See `FRONTEND-VULKAN.md`.
- `vulkan/smoke/`: aarch64 smoke test. JSON output. Not a game benchmark.
- Runner mode `vulkan` compares GLES and Vulkan with the same checksum rules.

`install_malisx2.sh` remains only for a probe that shows `mali_kbase` and no panfrost.

## Device steps

These steps have not been run on the handheld for this change.

1. Copy `vulkan/vk_probe.sh` to the card and run it. Confirm `route=panfrost-drm`, a render node, `libgallium-26.2.5.so`, and the glibc 2.39 runtime.
2. On a build machine, run `vulkan/build-panvk.sh`. Keep `BUILD.txt`. Do not copy the prefix over `/usr/lib/aarch64-linux-gnu/libEGL.so.1` or `libGLESv2.so.2`.
3. `sh vulkan/install_panvk.sh --from PREFIX`. That writes `.userdata/shared/pngc-panvk` with `lib/`, the ICD json, and `libvulkan.so.1`. Rollback: `sh vulkan/install_panvk.sh --uninstall`.
4. Build the Vulkan core with `./build-vulkan.sh` and the unchanged GLES core with `./build.sh`. Leave the card's `dolphin_libretro.so` where the log found it.
5. `sh vulkan/install-core.sh --core out/dolphin_vulkan_libretro.so`. That adds the Vulkan file and `NGCVK.pak`. Rollback: `sh vulkan/install-core.sh --uninstall`.
6. Rebase `vulkan/frontend-vulkan.patch` onto the private minarch, rebuild with `PNGC_VULKAN=1`, and keep the GLES fallback.
7. Keep using `NGC.pak` for the default GLES core. Select Vulkan with `NGCVK.pak` and a ROM path. That pak starts `dolphin_vulkan_libretro.so` and sets `dolphin_gfx_backend=vulkan` for that core only.
8. Run the smoke test through the same glibc 2.39 loader and the isolated prefix before any game. A software device must fail.
9. Compare with `benchmark-runner/pngc_bench.py vulkan --core .../dolphin_libretro.so --vulkan-core .../dolphin_vulkan_libretro.so`. Same SAME RUN CHECK `DF72F8B4`.

Do not replace the kernel, the panfrost module, the glibc 2.39 runtime, or the system Mesa GLES libraries.
