# minarch Vulkan context

The 2027-01-01 device log shows the running frontend:

- minarch is started by `/mnt/SDCARD/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1`
- the process maps `libEGL.so.1`, `libGLESv2.so.2`, `libgbm.so.1`, `/usr/lib/gbm/dri_gbm.so`, and `libgallium-26.2.5.so`
- SDL2 is mapped from `/tmp/sw/libSDL2-2.0.so.0`
- panfrost is the GPU DRM driver; sun4i-drm is the display engine
- the Dolphin core is `/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so`. That filename is the PNGC H700 GLES core and stays the default. The Vulkan build is the separate file `dolphin_vulkan_libretro.so`.

That is a Mesa GBM/EGL path. The private minarch source was not in the log.

## Public NextUI, for the patch base

LoveRetro/NextUI `b6ec1343c0a2636ddaf2502fde52cff237c67377` has no Vulkan negotiation, and its `SET_HW_RENDER` does not set GLES callbacks. The patch below is against that public tree. It has to be rebased onto the private minarch that actually ran on the card.

## What the patch does

`vulkan/frontend-vulkan.patch` adds `ma_vulkan.c`. Without `PNGC_VULKAN`, every entry point is a stub.

With `PNGC_VULKAN=1`:

1. The core may request `RETRO_HW_CONTEXT_VULKAN` and the negotiation interface.
2. minarch opens the first `/dev/dri/renderD*` node and creates a GBM device on that fd. That is the panfrost render path from the device log.
3. minarch opens the Vulkan loader, refuses a software device, and creates a headless surface (`VK_EXT_headless_surface`).
4. The core renders offscreen. minarch reads each image back to XRGB8888 and feeds that buffer to the existing video path, which on this card already presents through GBM/EGL.
5. If any of that fails, Vulkan does not start. The GLES core remains the fallback.

The patch does not take DRM master and does not use `VK_KHR_display`. The log shows minarch already owns the display buffers. A second scanout path would fight that.

PanVK on panfrost is the driver. The launch environment sets `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1` for Mali-G31, and `DISABLE_WSI_LAYER=1`. Mesa 26.2.5 reports Vulkan 1.0 for that GPU generation. The ICD manifest still says `1.4.354`, which is Mesa's own manifest value.

## Build

Against a clean public tree:

```
git apply frontend-vulkan.patch
# then build minarch with PNGC_VULKAN=1 and Vulkan headers on the include path
```

The patch was apply-checked against the public commit above. It has not been built into the private minarch and has not been run on the handheld.
