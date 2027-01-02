# PNGC experimental Vulkan backend

This is optional. The GLES core, `build.sh`, and the normal download stay as they are.
Nothing here is a new handheld measurement. The device facts below are from the user's
own logs dated 2027-01-01, stored for this task. They override earlier guesses.

Primary route: **Mesa PanVK on panfrost DRM**.
Secondary route, detected only: **mali_kbase**, then malisx2 if that ICD is installed.
If Vulkan init fails, or the frontend gives no Vulkan context, the Vulkan core falls back to GLES and logs why.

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
| Dolphin core mapped from `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so` | `NGC.txt` |
| GameCube pak folder `/mnt/sdcard/Emus/h700/NGC.pak` | `info.txt` |
| DRM framebuffer dump: XR24 640x480, pitch 2560, dma-buf attached to `1800000.gpu` | `info.txt` |
| No `libvulkan` and no Vulkan ICD path appears in `info.txt` | search of that file |
| Core wait lines in this log include 40.0, 40.7, 41.9, and 43.7 pictures/s, run ahead 1, game thread busy 84-89%, waiting for drawing 12-17%, main thread busy about 60%, in drawing loop about 80% | `NGC.txt`. Later lines in the same file also show other rates. Those are the core's own log, not a new run by this change. |

The GLES path on this image is Mesa Panfrost through GBM/EGL, under the glibc 2.39 runtime.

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

The ICD `library_path` is `../../../lib/libvulkan_panfrost.so`, relative to that JSON file. `api_version` is `1.0.0`. `env.sh` sets `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1` and points `VK_DRIVER_FILES` and `VK_ICD_FILENAMES` at that JSON.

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

`vulkan/build-panvk.sh` finished and staged an aarch64 prefix. That prefix has not been loaded on the handheld.

| Item | Result |
|---|---|
| Mesa | 26.2.5, tarball SHA-256 `794b3d1729075dae7ebd47c7283b7ca0cdb5dec668f7f11cc0a5d82f6138a0a5` |
| Compiler | `aarch64-linux-gnu-gcc (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0`, the same compiler string as `kernel-now.txt` |
| Cross libc | Ubuntu GLIBC 2.39-0ubuntu8 |
| `libvulkan_panfrost.so` | highest `GLIBC_2.38`. NEEDED `libdrm.so.2`, `libz.so.1`, `libm.so.6`, `libc.so.6`. SHA-256 `659024a74bce10f9609f3632e5af90aaca0fcc32827bb5483e641659b28b3bf2` |
| `libvulkan.so.1` | highest `GLIBC_2.38`. SHA-256 `a0e0dd231e0bc8fffe05c65e1901e4682f2cc84bd0abdb163f2732b7fae66ecf` |
| Gallium | not rebuilt. The device already maps `libgallium-26.2.5.so` |

`GLIBC_2.38` is below the device runtime 2.39. That is an ABI check of the cross build, not a device run.

## What was built

- `build-vulkan.sh`: applies `h700.patch`, `benchmark.patch`, then `pngc-vulkan.patch`. Output `dolphin_vulkan_libretro.so`.
- Core option `dolphin_gfx_backend` = `gles` (default), `vulkan`, or `auto`. Vulkan is used only in the Vulkan build, and only if the probe finds a hardware device and the frontend accepts Vulkan negotiation. Otherwise GLES.
- `vulkan/build-panvk.sh`: cross-builds Mesa 26.2.5 PanVK and the Vulkan loader for glibc 2.39. Gallium is not rebuilt. System Mesa is not replaced.
- `vulkan/install_panvk.sh`: installs that prefix at `.userdata/shared/pngc-panvk`, writes the ICD, sets the G31 gate, and `--uninstall` removes only that folder.
- Launch scripts start minarch through the same glibc 2.39 loader and library path as the device log, and add the isolated PanVK prefix. The GLES core is also looked up at `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so`.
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
4. Build the Vulkan core with `./build-vulkan.sh` and the unchanged GLES core with `./build.sh`.
5. Rebase `vulkan/frontend-vulkan.patch` onto the private minarch, rebuild with `PNGC_VULKAN=1`, and keep the GLES fallback.
6. Launch with the pak wrapper. `dolphin_gfx_backend=vulkan` selects Vulkan. The default stays `gles`.
7. Run the smoke test through the same glibc 2.39 loader and the isolated prefix before any game. A software device must fail.
8. Compare with `benchmark-runner/pngc_bench.py vulkan`. Same SAME RUN CHECK `DF72F8B4`.

Do not replace the kernel, the panfrost module, the glibc 2.39 runtime, or the system Mesa GLES libraries.
