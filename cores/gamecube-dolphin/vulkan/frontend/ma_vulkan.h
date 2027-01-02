#pragma once

#include <stdbool.h>
#include <libretro.h>

/* NextUI minarch Vulkan HW context. Compiled as stubs unless PNGC_VULKAN is set.
 * Frames are read back and handed to minarch's existing SDL present path.
 * Public BaseOS 2 uses SDL KMSDRM. Public NextUI H700 uses mali-fbdev SDL.
 * The user's private NextUI fork is not public; rebase this onto that fork.
 */

bool ma_vulkan_set_hw_render(struct retro_hw_render_callback* cb);
bool ma_vulkan_set_negotiation(const void* iface);
bool ma_vulkan_get_hw_render_interface(const void** out);
bool ma_vulkan_start(void);
void ma_vulkan_stop(void);
bool ma_vulkan_active(void);
/* If data is RETRO_HW_FRAME_BUFFER_VALID, read the last set_image back into
 * an XRGB8888 buffer and return that buffer. Otherwise return data unchanged.
 * pitch_out is set when a readback buffer is returned.
 */
const void* ma_vulkan_frame(const void* data, unsigned width, unsigned height, size_t* pitch_out);
