/* NextUI minarch Vulkan context for libretro cores.
 * Creates a Vulkan instance and device through the core negotiation interface,
 * gives the core a headless surface so Dolphin's libretro swapchain can query
 * capabilities, then reads each set_image back to XRGB8888. minarch keeps the
 * display and presents those pixels through its existing SDL path.
 *
 * Device log 2027-01-01: minarch maps libEGL, libgbm, dri_gbm.so and
 * libgallium-26.2.5.so, plus SDL2. Panfrost is DRM minor 0; sun4i-drm is
 * the display engine on minor 1. This context opens the panfrost render
 * node and a GBM device on that fd, then gives Dolphin a headless surface.
 * Frames are read back and handed to minarch, which already presents
 * through that GBM/EGL path. VK_KHR_display is not used: taking DRM master
 * would fight the display minarch already owns.
 *
 * Built only when PNGC_VULKAN is defined. Otherwise every entry point is a stub
 * and minarch behaves as before. If Vulkan setup fails, the caller keeps the
 * GLES core path.
 */

#include "ma_vulkan.h"

#include <stdio.h>

#ifndef PNGC_VULKAN

bool ma_vulkan_set_hw_render(struct retro_hw_render_callback* cb)
{
	(void)cb;
	return false;
}
bool ma_vulkan_set_negotiation(const void* iface)
{
	(void)iface;
	return false;
}
bool ma_vulkan_get_hw_render_interface(const void** out)
{
	(void)out;
	return false;
}
bool ma_vulkan_start(void) { return false; }
void ma_vulkan_stop(void) {}
bool ma_vulkan_active(void) { return false; }
const void* ma_vulkan_frame(const void* data, unsigned width, unsigned height, size_t* pitch_out)
{
	(void)width;
	(void)height;
	(void)pitch_out;
	return data;
}

#else

#include <dlfcn.h>
#include <fcntl.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define VK_NO_PROTOTYPES
#include <vulkan/vulkan.h>
#include <libretro_vulkan.h>

static void* g_lib;
static PFN_vkGetInstanceProcAddr gipa;
static PFN_vkGetDeviceProcAddr gdpa;

static struct retro_hw_render_callback g_hw;
static const struct retro_hw_render_context_negotiation_interface_vulkan* g_nego;
static struct retro_hw_render_interface_vulkan g_iface;
static int g_hw_requested;
static int g_active;

static VkInstance g_instance;
static VkPhysicalDevice g_gpu;
static VkDevice g_device;
static VkQueue g_queue;
static uint32_t g_qfam;
static VkSurfaceKHR g_surface;
static VkCommandPool g_pool;
static VkCommandBuffer g_cmd;
static VkBuffer g_readback;
static VkDeviceMemory g_readmem;
static VkDeviceSize g_readsize;
static uint32_t* g_pixels;
static unsigned g_pw, g_ph;
static int g_drm_fd = -1;
static void* g_gbm;
static void* g_gbm_dev;
static struct retro_vulkan_image g_image;
static int g_have_image;
static VkFormat g_format;

#define GI(name) PFN_##name name = (PFN_##name)gipa(g_instance, #name)
#define GD(name) PFN_##name name = (PFN_##name)gdpa(g_device, #name)

static void logmsg(const char* msg)
{
	fprintf(stderr, "minarch vulkan: %s\n", msg);
}

static int software_device(const VkPhysicalDeviceProperties* props)
{
	if (props->deviceType == VK_PHYSICAL_DEVICE_TYPE_CPU)
		return 1;
	return strstr(props->deviceName, "llvmpipe") || strstr(props->deviceName, "lavapipe") ||
	       strstr(props->deviceName, "SwiftShader");
}

static int load_loader(void)
{
	if (gipa)
		return 1;
	g_lib = dlopen("libvulkan.so.1", RTLD_NOW | RTLD_LOCAL);
	if (!g_lib)
		g_lib = dlopen("libvulkan.so", RTLD_NOW | RTLD_LOCAL);
	if (!g_lib)
	{
		logmsg("libvulkan.so.1 not found");
		return 0;
	}
	gipa = (PFN_vkGetInstanceProcAddr)dlsym(g_lib, "vkGetInstanceProcAddr");
	if (!gipa)
	{
		logmsg("vkGetInstanceProcAddr missing");
		return 0;
	}
	return 1;
}

static int hardware_present(void)
{
	PFN_vkCreateInstance create_instance;
	PFN_vkDestroyInstance destroy_instance;
	PFN_vkEnumeratePhysicalDevices enumerate;
	PFN_vkGetPhysicalDeviceProperties get_props;
	VkApplicationInfo app;
	VkInstanceCreateInfo ci;
	VkInstance instance = VK_NULL_HANDLE;
	uint32_t count = 0, i;
	int hardware = 0;

	if (!load_loader())
		return 0;
	create_instance = (PFN_vkCreateInstance)gipa(NULL, "vkCreateInstance");
	if (!create_instance)
		return 0;
	memset(&app, 0, sizeof(app));
	app.sType = VK_STRUCTURE_TYPE_APPLICATION_INFO;
	app.apiVersion = VK_API_VERSION_1_0;
	memset(&ci, 0, sizeof(ci));
	ci.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO;
	ci.pApplicationInfo = &app;
	if (create_instance(&ci, NULL, &instance) != VK_SUCCESS)
	{
		logmsg("probe vkCreateInstance failed");
		return 0;
	}
	destroy_instance = (PFN_vkDestroyInstance)gipa(instance, "vkDestroyInstance");
	enumerate = (PFN_vkEnumeratePhysicalDevices)gipa(instance, "vkEnumeratePhysicalDevices");
	get_props = (PFN_vkGetPhysicalDeviceProperties)gipa(instance, "vkGetPhysicalDeviceProperties");
	if (enumerate && get_props)
	{
		enumerate(instance, &count, NULL);
		for (i = 0; i < count; i++)
		{
			VkPhysicalDevice devices[8];
			VkPhysicalDeviceProperties props;
			uint32_t n = count > 8 ? 8 : count;
			enumerate(instance, &n, devices);
			get_props(devices[i < n ? i : 0], &props);
			if (i < n && !software_device(&props))
				hardware = 1;
		}
	}
	if (destroy_instance)
		destroy_instance(instance, NULL);
	if (!hardware)
		logmsg("no hardware Vulkan device");
	return hardware;
}

bool ma_vulkan_set_hw_render(struct retro_hw_render_callback* cb)
{
	if (!cb || cb->context_type != RETRO_HW_CONTEXT_VULKAN)
		return false;
	if (!hardware_present())
		return false;
	g_hw = *cb;
	g_hw_requested = 1;
	logmsg("core requested a Vulkan context");
	return true;
}

bool ma_vulkan_set_negotiation(const void* iface)
{
	const struct retro_hw_render_context_negotiation_interface_vulkan* n = iface;
	if (!n || n->interface_type != RETRO_HW_RENDER_CONTEXT_NEGOTIATION_INTERFACE_VULKAN)
		return false;
	g_nego = n;
	return true;
}

static VKAPI_ATTR VkBool32 VKAPI_CALL noop_debug(VkDebugUtilsMessageSeverityFlagBitsEXT severity,
						 VkDebugUtilsMessageTypeFlagsEXT types,
						 const VkDebugUtilsMessengerCallbackDataEXT* data, void* user)
{
	(void)severity;
	(void)types;
	(void)data;
	(void)user;
	return VK_FALSE;
}

static VkInstance create_instance_wrapper(void* opaque, const VkInstanceCreateInfo* create_info)
{
	PFN_vkCreateInstance create_instance = (PFN_vkCreateInstance)gipa(NULL, "vkCreateInstance");
	VkInstance instance = VK_NULL_HANDLE;
	(void)opaque;
	(void)noop_debug;
	if (!create_instance || create_instance(create_info, NULL, &instance) != VK_SUCCESS)
		return VK_NULL_HANDLE;
	return instance;
}

static VkDevice create_device_wrapper(VkPhysicalDevice gpu, void* opaque, const VkDeviceCreateInfo* create_info)
{
	PFN_vkCreateDevice create_device;
	VkDevice device = VK_NULL_HANDLE;
	(void)opaque;
	create_device = (PFN_vkCreateDevice)gipa(g_instance, "vkCreateDevice");
	if (!create_device || create_device(gpu, create_info, NULL, &device) != VK_SUCCESS)
		return VK_NULL_HANDLE;
	return device;
}

static int open_drm_gbm(void)
{
	char path[32];
	int i;
	void* (*create_device)(int);
	const char* node = NULL;

	for (i = 128; i < 144; i++)
	{
		snprintf(path, sizeof(path), "/dev/dri/renderD%d", i);
		if (access(path, F_OK) == 0)
		{
			node = path;
			break;
		}
	}
	if (!node)
	{
		logmsg("no /dev/dri/renderD* node; panfrost render path is missing");
		return 0;
	}
	g_drm_fd = open(node, O_RDWR | O_CLOEXEC);
	if (g_drm_fd < 0)
	{
		fprintf(stderr, "minarch vulkan: cannot open %s\n", node);
		return 0;
	}
	g_gbm = dlopen("libgbm.so.1", RTLD_NOW | RTLD_LOCAL);
	if (!g_gbm)
	{
		logmsg("libgbm.so.1 not found");
		return 0;
	}
	create_device = (void* (*)(int))dlsym(g_gbm, "gbm_create_device");
	if (!create_device)
	{
		logmsg("gbm_create_device missing");
		return 0;
	}
	g_gbm_dev = create_device(g_drm_fd);
	if (!g_gbm_dev)
	{
		logmsg("gbm_create_device failed on the panfrost render node");
		return 0;
	}
	fprintf(stderr, "minarch vulkan: DRM/GBM ready on %s\n", node);
	return 1;
}

static void close_drm_gbm(void)
{
	void (*destroy_device)(void*);
	if (g_gbm_dev && g_gbm)
	{
		destroy_device = (void (*)(void*))dlsym(g_gbm, "gbm_device_destroy");
		if (destroy_device)
			destroy_device(g_gbm_dev);
	}
	g_gbm_dev = NULL;
	if (g_gbm)
		dlclose(g_gbm);
	g_gbm = NULL;
	if (g_drm_fd >= 0)
		close(g_drm_fd);
	g_drm_fd = -1;
}

static int create_surface(void)
{
	PFN_vkCreateHeadlessSurfaceEXT create_headless;
	VkHeadlessSurfaceCreateInfoEXT ci;
	create_headless = (PFN_vkCreateHeadlessSurfaceEXT)gipa(g_instance, "vkCreateHeadlessSurfaceEXT");
	if (!create_headless)
	{
		logmsg("VK_EXT_headless_surface is missing; cannot give Dolphin a surface without taking the framebuffer");
		return 0;
	}
	memset(&ci, 0, sizeof(ci));
	ci.sType = VK_STRUCTURE_TYPE_HEADLESS_SURFACE_CREATE_INFO_EXT;
	if (create_headless(g_instance, &ci, NULL, &g_surface) != VK_SUCCESS)
	{
		logmsg("vkCreateHeadlessSurfaceEXT failed");
		g_surface = VK_NULL_HANDLE;
		return 0;
	}
	return 1;
}

static uint32_t find_memory(uint32_t bits, VkMemoryPropertyFlags want)
{
	PFN_vkGetPhysicalDeviceMemoryProperties get_mem =
		(PFN_vkGetPhysicalDeviceMemoryProperties)gipa(g_instance, "vkGetPhysicalDeviceMemoryProperties");
	VkPhysicalDeviceMemoryProperties props;
	uint32_t i;
	get_mem(g_gpu, &props);
	for (i = 0; i < props.memoryTypeCount; i++)
	{
		if ((bits & (1u << i)) && (props.memoryTypes[i].propertyFlags & want) == want)
			return i;
	}
	return UINT32_MAX;
}

static int ensure_readback(unsigned width, unsigned height)
{
	GD(vkCreateBuffer);
	GD(vkGetBufferMemoryRequirements);
	GD(vkAllocateMemory);
	GD(vkBindBufferMemory);
	GD(vkDestroyBuffer);
	GD(vkFreeMemory);
	VkDeviceSize need = (VkDeviceSize)width * height * 4;
	if (g_readback && g_readsize >= need && g_pw == width && g_ph == height)
		return 1;
	if (g_readback)
	{
		vkDestroyBuffer(g_device, g_readback, NULL);
		vkFreeMemory(g_device, g_readmem, NULL);
		g_readback = VK_NULL_HANDLE;
	}
	free(g_pixels);
	g_pixels = malloc((size_t)need);
	if (!g_pixels)
		return 0;
	{
		VkBufferCreateInfo bi;
		VkMemoryRequirements req;
		VkMemoryAllocateInfo ai;
		memset(&bi, 0, sizeof(bi));
		bi.sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO;
		bi.size = need;
		bi.usage = VK_BUFFER_USAGE_TRANSFER_DST_BIT;
		if (vkCreateBuffer(g_device, &bi, NULL, &g_readback) != VK_SUCCESS)
			return 0;
		vkGetBufferMemoryRequirements(g_device, g_readback, &req);
		memset(&ai, 0, sizeof(ai));
		ai.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO;
		ai.allocationSize = req.size;
		ai.memoryTypeIndex = find_memory(req.memoryTypeBits, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT |
									 VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
		if (ai.memoryTypeIndex == UINT32_MAX || vkAllocateMemory(g_device, &ai, NULL, &g_readmem) != VK_SUCCESS)
			return 0;
		vkBindBufferMemory(g_device, g_readback, g_readmem, 0);
		g_readsize = need;
		g_pw = width;
		g_ph = height;
	}
	return 1;
}

static void set_image(void* handle, const struct retro_vulkan_image* image, uint32_t num_semaphores,
		      const VkSemaphore* semaphores, uint32_t src_queue_family)
{
	(void)handle;
	(void)num_semaphores;
	(void)semaphores;
	(void)src_queue_family;
	if (!image)
		return;
	g_image = *image;
	g_format = image->create_info.format;
	g_have_image = 1;
}

static uint32_t get_sync_index(void* handle)
{
	(void)handle;
	return 0;
}
static uint32_t get_sync_index_mask(void* handle)
{
	(void)handle;
	return 1;
}
static void set_command_buffers(void* handle, uint32_t num_cmd, const VkCommandBuffer* cmd)
{
	(void)handle;
	(void)num_cmd;
	(void)cmd;
}
static void wait_sync_index(void* handle)
{
	GD(vkQueueWaitIdle);
	(void)handle;
	if (g_device && vkQueueWaitIdle)
		vkQueueWaitIdle(g_queue);
}
static void lock_queue(void* handle) { (void)handle; }
static void unlock_queue(void* handle) { (void)handle; }
static void set_signal_semaphore(void* handle, VkSemaphore semaphore)
{
	(void)handle;
	(void)semaphore;
}

bool ma_vulkan_start(void)
{
	const VkApplicationInfo* app;
	const char* exts[3];
	uint32_t next = 0;
	VkInstanceCreateInfo ici;
	struct retro_vulkan_context ctx;
	uint32_t ndev = 0, i;
	PFN_vkEnumeratePhysicalDevices enumerate;
	PFN_vkGetPhysicalDeviceProperties get_props;
	PFN_vkCreateCommandPool create_pool;
	PFN_vkAllocateCommandBuffers alloc_cmd;

	if (!g_hw_requested)
		return false;
	if (!g_nego || !g_nego->create_device2)
	{
		logmsg("core did not provide Vulkan negotiation v2");
		return false;
	}
	if (!open_drm_gbm())
		return false;
	if (!load_loader())
	{
		close_drm_gbm();
		return false;
	}

	app = g_nego->get_application_info ? g_nego->get_application_info() : NULL;
	exts[next++] = VK_KHR_SURFACE_EXTENSION_NAME;
	exts[next++] = VK_EXT_HEADLESS_SURFACE_EXTENSION_NAME;
	memset(&ici, 0, sizeof(ici));
	ici.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO;
	ici.pApplicationInfo = app;
	ici.enabledExtensionCount = next;
	ici.ppEnabledExtensionNames = exts;
	g_instance = create_instance_wrapper(NULL, &ici);
	if (!g_instance)
	{
		logmsg("instance with headless surface failed");
		return false;
	}
	if (!create_surface())
		return false;

	enumerate = (PFN_vkEnumeratePhysicalDevices)gipa(g_instance, "vkEnumeratePhysicalDevices");
	get_props = (PFN_vkGetPhysicalDeviceProperties)gipa(g_instance, "vkGetPhysicalDeviceProperties");
	enumerate(g_instance, &ndev, NULL);
	g_gpu = VK_NULL_HANDLE;
	for (i = 0; i < ndev; i++)
	{
		VkPhysicalDevice devices[8];
		VkPhysicalDeviceProperties props;
		uint32_t n = ndev > 8 ? 8 : ndev;
		enumerate(g_instance, &n, devices);
		if (i >= n)
			break;
		get_props(devices[i], &props);
		fprintf(stderr, "minarch vulkan: device %u '%s'%s\n", i, props.deviceName,
			software_device(&props) ? " SOFTWARE" : "");
		if (!software_device(&props) && g_gpu == VK_NULL_HANDLE)
			g_gpu = devices[i];
	}
	if (g_gpu == VK_NULL_HANDLE)
	{
		logmsg("refusing software-only Vulkan");
		return false;
	}

	memset(&ctx, 0, sizeof(ctx));
	if (!g_nego->create_device2(&ctx, g_instance, g_gpu, g_surface, gipa, create_device_wrapper, NULL))
	{
		logmsg("core create_device2 failed");
		return false;
	}
	g_device = ctx.device;
	g_queue = ctx.queue;
	g_qfam = ctx.queue_family_index;
	gdpa = (PFN_vkGetDeviceProcAddr)gipa(g_instance, "vkGetDeviceProcAddr");
	if (!g_device || !gdpa)
		return false;

	create_pool = (PFN_vkCreateCommandPool)gdpa(g_device, "vkCreateCommandPool");
	alloc_cmd = (PFN_vkAllocateCommandBuffers)gdpa(g_device, "vkAllocateCommandBuffers");
	{
		VkCommandPoolCreateInfo pci;
		VkCommandBufferAllocateInfo cai;
		memset(&pci, 0, sizeof(pci));
		pci.sType = VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO;
		pci.queueFamilyIndex = g_qfam;
		pci.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
		if (create_pool(g_device, &pci, NULL, &g_pool) != VK_SUCCESS)
			return false;
		memset(&cai, 0, sizeof(cai));
		cai.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO;
		cai.commandPool = g_pool;
		cai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
		cai.commandBufferCount = 1;
		if (alloc_cmd(g_device, &cai, &g_cmd) != VK_SUCCESS)
			return false;
	}

	memset(&g_iface, 0, sizeof(g_iface));
	g_iface.interface_type = RETRO_HW_RENDER_INTERFACE_VULKAN;
	g_iface.interface_version = RETRO_HW_RENDER_INTERFACE_VULKAN_VERSION;
	g_iface.handle = &g_iface;
	g_iface.instance = g_instance;
	g_iface.gpu = g_gpu;
	g_iface.device = g_device;
	g_iface.get_device_proc_addr = gdpa;
	g_iface.get_instance_proc_addr = gipa;
	g_iface.queue = g_queue;
	g_iface.queue_index = g_qfam;
	g_iface.set_image = set_image;
	g_iface.get_sync_index = get_sync_index;
	g_iface.get_sync_index_mask = get_sync_index_mask;
	g_iface.set_command_buffers = set_command_buffers;
	g_iface.wait_sync_index = wait_sync_index;
	g_iface.lock_queue = lock_queue;
	g_iface.unlock_queue = unlock_queue;
	g_iface.set_signal_semaphore = set_signal_semaphore;

	if (g_hw.context_reset)
		g_hw.context_reset();
	g_active = 1;
	logmsg("Vulkan context ready; frames are read back for minarch to present");
	return true;
}

bool ma_vulkan_get_hw_render_interface(const void** out)
{
	if (!out || !g_device)
		return false;
	*out = &g_iface;
	return true;
}

bool ma_vulkan_active(void) { return g_active; }

const void* ma_vulkan_frame(const void* data, unsigned width, unsigned height, size_t* pitch_out)
{
	GD(vkBeginCommandBuffer);
	GD(vkEndCommandBuffer);
	GD(vkCmdPipelineBarrier);
	GD(vkCmdCopyImageToBuffer);
	GD(vkQueueSubmit);
	GD(vkQueueWaitIdle);
	GD(vkMapMemory);
	GD(vkUnmapMemory);
	GD(vkResetCommandBuffer);
	VkImage image;
	VkCommandBufferBeginInfo begin;
	VkImageMemoryBarrier barrier;
	VkBufferImageCopy region;
	void* mapped;
	unsigned x, y;

	if (data != RETRO_HW_FRAME_BUFFER_VALID || !g_active || !g_have_image)
		return data;
	image = g_image.create_info.image;
	if (!image || !ensure_readback(width, height))
		return NULL;

	vkResetCommandBuffer(g_cmd, 0);
	memset(&begin, 0, sizeof(begin));
	begin.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO;
	begin.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
	vkBeginCommandBuffer(g_cmd, &begin);

	memset(&barrier, 0, sizeof(barrier));
	barrier.sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER;
	barrier.srcAccessMask = VK_ACCESS_SHADER_READ_BIT;
	barrier.dstAccessMask = VK_ACCESS_TRANSFER_READ_BIT;
	barrier.oldLayout = g_image.image_layout;
	barrier.newLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
	barrier.srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
	barrier.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
	barrier.image = image;
	barrier.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
	barrier.subresourceRange.levelCount = 1;
	barrier.subresourceRange.layerCount = 1;
	vkCmdPipelineBarrier(g_cmd, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, 0,
			     0, NULL, 0, NULL, 1, &barrier);

	memset(&region, 0, sizeof(region));
	region.imageSubresource.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
	region.imageSubresource.layerCount = 1;
	region.imageExtent.width = width;
	region.imageExtent.height = height;
	region.imageExtent.depth = 1;
	vkCmdCopyImageToBuffer(g_cmd, image, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, g_readback, 1, &region);

	barrier.srcAccessMask = VK_ACCESS_TRANSFER_READ_BIT;
	barrier.dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
	barrier.oldLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
	barrier.newLayout = g_image.image_layout;
	vkCmdPipelineBarrier(g_cmd, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, 0,
			     0, NULL, 0, NULL, 1, &barrier);
	vkEndCommandBuffer(g_cmd);
	{
		VkSubmitInfo si;
		memset(&si, 0, sizeof(si));
		si.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
		si.commandBufferCount = 1;
		si.pCommandBuffers = &g_cmd;
		vkQueueSubmit(g_queue, 1, &si, VK_NULL_HANDLE);
		vkQueueWaitIdle(g_queue);
	}
	vkMapMemory(g_device, g_readmem, 0, VK_WHOLE_SIZE, 0, &mapped);
	/* minarch XRGB8888 is 0x00RRGGBB. BGRA memory matches that layout. */
	for (y = 0; y < height; y++)
	{
		for (x = 0; x < width; x++)
		{
			const unsigned char* p = (const unsigned char*)mapped + ((size_t)y * width + x) * 4;
			uint32_t px;
			if (g_format == VK_FORMAT_R8G8B8A8_UNORM || g_format == VK_FORMAT_R8G8B8A8_SRGB)
				px = ((uint32_t)p[0] << 16) | ((uint32_t)p[1] << 8) | (uint32_t)p[2];
			else
				px = ((uint32_t)p[2] << 16) | ((uint32_t)p[1] << 8) | (uint32_t)p[0];
			g_pixels[(size_t)y * width + x] = px;
		}
	}
	vkUnmapMemory(g_device, g_readmem);
	if (pitch_out)
		*pitch_out = (size_t)width * 4;
	return g_pixels;
}

void ma_vulkan_stop(void)
{
	if (g_hw.context_destroy && g_active)
		g_hw.context_destroy();
	g_active = 0;
	g_have_image = 0;
	g_hw_requested = 0;
	close_drm_gbm();
}

#endif
