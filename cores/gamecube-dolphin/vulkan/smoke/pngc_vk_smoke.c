/* PNGC Vulkan smoke test. Standalone. Prints one JSON object.
 * Rejects software devices unless PNGC_ALLOW_SOFTWARE_GPU=1. Optional --present and --soak N.
 * Build: vulkan/smoke/build.sh
 */
#define _POSIX_C_SOURCE 200809L
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define VK_NO_PROTOTYPES
#include <vulkan/vulkan.h>

#include "pngc_vk_spirv.h"

static void* g_lib;
static PFN_vkGetInstanceProcAddr gipa;
static PFN_vkGetDeviceProcAddr gdpa;

#define LOAD_INSTANCE(inst, name) PFN_##name name = (PFN_##name)gipa(inst, #name)
#define LOAD_DEVICE(dev, name) PFN_##name name = (PFN_##name)gdpa(dev, #name)

static void json_escape(const char* in, char* out, size_t n)
{
  size_t o = 0;
  for (; in && *in && o + 2 < n; ++in)
  {
    if (*in == '"' || *in == '\\')
      out[o++] = '\\';
    if ((unsigned char)*in < 32)
      continue;
    out[o++] = *in;
  }
  out[o] = 0;
}

static int software_name(const char* name)
{
  char buf[256];
  size_t i;
  if (!name)
    return 0;
  for (i = 0; name[i] && i + 1 < sizeof(buf); ++i)
  {
    char c = name[i];
    if (c >= 'A' && c <= 'Z')
      c = (char)(c - 'A' + 'a');
    buf[i] = c;
  }
  buf[i] = 0;
  return strstr(buf, "llvmpipe") || strstr(buf, "lavapipe") || strstr(buf, "swiftshader");
}

static uint32_t find_memory(VkPhysicalDeviceMemoryProperties* mp, uint32_t bits, VkMemoryPropertyFlags flags)
{
  uint32_t i;
  for (i = 0; i < mp->memoryTypeCount; ++i)
  {
    if ((bits & (1u << i)) && (mp->memoryTypes[i].propertyFlags & flags) == flags)
      return i;
  }
  return UINT32_MAX;
}

static uint32_t checksum_bytes(const uint8_t* p, size_t n)
{
  uint32_t h = 2166136261u;
  size_t i;
  for (i = 0; i < n; ++i)
  {
    h ^= p[i];
    h *= 16777619u;
  }
  return h;
}

int main(int argc, char** argv)
{
  int soak = 0;
  int want_present = 0;
  int i;
  for (i = 1; i < argc; ++i)
  {
    if (!strcmp(argv[i], "--soak") && i + 1 < argc)
      soak = atoi(argv[++i]);
    else if (!strcmp(argv[i], "--present"))
      want_present = 1;
    else if (!strcmp(argv[i], "--help"))
    {
      fprintf(stderr, "usage: pngc_vk_smoke [--soak SECONDS] [--present]\n");
      return 2;
    }
  }

  const char* fail = NULL;
  char device_name[256] = "";
  char api[32] = "";
  uint32_t driver_version = 0;
  uint32_t vendor = 0;
  int software = 0;
  int compute_ok = 0;
  int draw_ok = 0;
  uint32_t draw_sum = 0;
  int present_ok = 0;
  const char* present_note = "skipped";
  int soak_frames = 0;

  g_lib = dlopen("libvulkan.so.1", RTLD_NOW | RTLD_LOCAL);
  if (!g_lib)
    g_lib = dlopen("libvulkan.so", RTLD_NOW | RTLD_LOCAL);
  if (!g_lib)
  {
    printf("{\"ok\":false,\"error\":\"libvulkan not found\"}\n");
    return 1;
  }
  gipa = (PFN_vkGetInstanceProcAddr)dlsym(g_lib, "vkGetInstanceProcAddr");
  if (!gipa)
  {
    printf("{\"ok\":false,\"error\":\"vkGetInstanceProcAddr missing\"}\n");
    return 1;
  }

  LOAD_INSTANCE(NULL, vkCreateInstance);
  VkApplicationInfo app = {VK_STRUCTURE_TYPE_APPLICATION_INFO};
  app.pApplicationName = "pngc-vk-smoke";
  app.apiVersion = VK_API_VERSION_1_0;
  VkInstanceCreateInfo ici = {VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
  ici.pApplicationInfo = &app;
  VkInstance instance = VK_NULL_HANDLE;
  if (!vkCreateInstance || vkCreateInstance(&ici, NULL, &instance) != VK_SUCCESS)
  {
    printf("{\"ok\":false,\"error\":\"vkCreateInstance failed\"}\n");
    return 1;
  }

  LOAD_INSTANCE(instance, vkDestroyInstance);
  LOAD_INSTANCE(instance, vkEnumeratePhysicalDevices);
  LOAD_INSTANCE(instance, vkGetPhysicalDeviceProperties);
  LOAD_INSTANCE(instance, vkGetPhysicalDeviceQueueFamilyProperties);
  LOAD_INSTANCE(instance, vkGetPhysicalDeviceMemoryProperties);
  LOAD_INSTANCE(instance, vkCreateDevice);
  LOAD_INSTANCE(instance, vkGetDeviceProcAddr);

  uint32_t ndev = 0;
  vkEnumeratePhysicalDevices(instance, &ndev, NULL);
  if (!ndev)
  {
    printf("{\"ok\":false,\"error\":\"no Vulkan physical device\"}\n");
    vkDestroyInstance(instance, NULL);
    return 1;
  }
  VkPhysicalDevice* devs = calloc(ndev, sizeof(*devs));
  vkEnumeratePhysicalDevices(instance, &ndev, devs);
  VkPhysicalDevice gpu = VK_NULL_HANDLE;
  VkPhysicalDeviceProperties props;
  memset(&props, 0, sizeof(props));
  for (i = 0; i < (int)ndev; ++i)
  {
    VkPhysicalDeviceProperties p;
    vkGetPhysicalDeviceProperties(devs[i], &p);
    if (p.deviceType == VK_PHYSICAL_DEVICE_TYPE_CPU || software_name(p.deviceName))
      continue;
    gpu = devs[i];
    props = p;
    break;
  }
  if (gpu == VK_NULL_HANDLE)
  {
    const char* allow = getenv("PNGC_ALLOW_SOFTWARE_GPU");
    vkGetPhysicalDeviceProperties(devs[0], &props);
    software = 1;
    json_escape(props.deviceName, device_name, sizeof(device_name));
    if (!(allow && strcmp(allow, "1") == 0))
    {
      printf("{\"ok\":false,\"software\":true,\"device\":\"%s\",\"error\":\"software Vulkan device refused\"}\n",
             device_name);
      free(devs);
      vkDestroyInstance(instance, NULL);
      return 1;
    }
    fprintf(stderr,
            "PNGC WARNING: PNGC_ALLOW_SOFTWARE_GPU=1. Smoke test is using software Vulkan device '%s'. "
            "This is not a handheld result.\n",
            props.deviceName);
    gpu = devs[0];
  }
  free(devs);
  json_escape(props.deviceName, device_name, sizeof(device_name));
  snprintf(api, sizeof(api), "%u.%u.%u", VK_VERSION_MAJOR(props.apiVersion),
           VK_VERSION_MINOR(props.apiVersion), VK_VERSION_PATCH(props.apiVersion));
  driver_version = props.driverVersion;
  vendor = props.vendorID;

  uint32_t nq = 0;
  vkGetPhysicalDeviceQueueFamilyProperties(gpu, &nq, NULL);
  VkQueueFamilyProperties* qprops = calloc(nq, sizeof(*qprops));
  vkGetPhysicalDeviceQueueFamilyProperties(gpu, &nq, qprops);
  uint32_t qfam = UINT32_MAX;
  for (i = 0; i < (int)nq; ++i)
  {
    if (qprops[i].queueFlags & VK_QUEUE_GRAPHICS_BIT)
    {
      qfam = (uint32_t)i;
      break;
    }
  }
  free(qprops);
  if (qfam == UINT32_MAX)
  {
    fail = "no graphics queue";
    goto done_instance;
  }

  float prio = 1.0f;
  VkDeviceQueueCreateInfo qci = {VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
  qci.queueFamilyIndex = qfam;
  qci.queueCount = 1;
  qci.pQueuePriorities = &prio;
  VkDeviceCreateInfo dci = {VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
  dci.queueCreateInfoCount = 1;
  dci.pQueueCreateInfos = &qci;
  VkDevice device = VK_NULL_HANDLE;
  if (vkCreateDevice(gpu, &dci, NULL, &device) != VK_SUCCESS)
  {
    fail = "vkCreateDevice failed";
    goto done_instance;
  }
  gdpa = vkGetDeviceProcAddr;

  LOAD_DEVICE(device, vkDestroyDevice);
  LOAD_DEVICE(device, vkGetDeviceQueue);
  LOAD_DEVICE(device, vkCreateBuffer);
  LOAD_DEVICE(device, vkDestroyBuffer);
  LOAD_DEVICE(device, vkGetBufferMemoryRequirements);
  LOAD_DEVICE(device, vkAllocateMemory);
  LOAD_DEVICE(device, vkFreeMemory);
  LOAD_DEVICE(device, vkBindBufferMemory);
  LOAD_DEVICE(device, vkMapMemory);
  LOAD_DEVICE(device, vkUnmapMemory);
  LOAD_DEVICE(device, vkCreateShaderModule);
  LOAD_DEVICE(device, vkDestroyShaderModule);
  LOAD_DEVICE(device, vkCreateDescriptorSetLayout);
  LOAD_DEVICE(device, vkDestroyDescriptorSetLayout);
  LOAD_DEVICE(device, vkCreatePipelineLayout);
  LOAD_DEVICE(device, vkDestroyPipelineLayout);
  LOAD_DEVICE(device, vkCreateComputePipelines);
  LOAD_DEVICE(device, vkDestroyPipeline);
  LOAD_DEVICE(device, vkCreateDescriptorPool);
  LOAD_DEVICE(device, vkDestroyDescriptorPool);
  LOAD_DEVICE(device, vkAllocateDescriptorSets);
  LOAD_DEVICE(device, vkUpdateDescriptorSets);
  LOAD_DEVICE(device, vkCreateCommandPool);
  LOAD_DEVICE(device, vkDestroyCommandPool);
  LOAD_DEVICE(device, vkAllocateCommandBuffers);
  LOAD_DEVICE(device, vkBeginCommandBuffer);
  LOAD_DEVICE(device, vkEndCommandBuffer);
  LOAD_DEVICE(device, vkCmdBindPipeline);
  LOAD_DEVICE(device, vkCmdBindDescriptorSets);
  LOAD_DEVICE(device, vkCmdDispatch);
  LOAD_DEVICE(device, vkQueueSubmit);
  LOAD_DEVICE(device, vkQueueWaitIdle);
  LOAD_DEVICE(device, vkCreateImage);
  LOAD_DEVICE(device, vkDestroyImage);
  LOAD_DEVICE(device, vkGetImageMemoryRequirements);
  LOAD_DEVICE(device, vkBindImageMemory);
  LOAD_DEVICE(device, vkCreateImageView);
  LOAD_DEVICE(device, vkDestroyImageView);
  LOAD_DEVICE(device, vkCreateSampler);
  LOAD_DEVICE(device, vkDestroySampler);
  LOAD_DEVICE(device, vkCreateRenderPass);
  LOAD_DEVICE(device, vkDestroyRenderPass);
  LOAD_DEVICE(device, vkCreateFramebuffer);
  LOAD_DEVICE(device, vkDestroyFramebuffer);
  LOAD_DEVICE(device, vkCreateGraphicsPipelines);
  LOAD_DEVICE(device, vkCmdBeginRenderPass);
  LOAD_DEVICE(device, vkCmdEndRenderPass);
  LOAD_DEVICE(device, vkCmdDraw);
  LOAD_DEVICE(device, vkCmdCopyImageToBuffer);
  LOAD_DEVICE(device, vkCmdPipelineBarrier);
  LOAD_DEVICE(device, vkCreateFence);
  LOAD_DEVICE(device, vkDestroyFence);
  LOAD_DEVICE(device, vkWaitForFences);
  LOAD_DEVICE(device, vkResetFences);

  VkQueue queue;
  vkGetDeviceQueue(device, qfam, 0, &queue);
  VkPhysicalDeviceMemoryProperties memprops;
  vkGetPhysicalDeviceMemoryProperties(gpu, &memprops);

  /* Compute */
  const uint32_t count = 256;
  VkBufferCreateInfo bci = {VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
  bci.size = count * sizeof(uint32_t);
  bci.usage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
  VkBuffer buf = VK_NULL_HANDLE;
  vkCreateBuffer(device, &bci, NULL, &buf);
  VkMemoryRequirements breq;
  vkGetBufferMemoryRequirements(device, buf, &breq);
  uint32_t btype = find_memory(&memprops, breq.memoryTypeBits,
                               VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
  VkMemoryAllocateInfo mai = {VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
  mai.allocationSize = breq.size;
  mai.memoryTypeIndex = btype;
  VkDeviceMemory bmem = VK_NULL_HANDLE;
  if (btype == UINT32_MAX || vkAllocateMemory(device, &mai, NULL, &bmem) != VK_SUCCESS)
  {
    fail = "compute buffer memory failed";
    goto done_device;
  }
  vkBindBufferMemory(device, buf, bmem, 0);

  VkShaderModuleCreateInfo smi = {VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
  smi.codeSize = k_compute_spv_words * 4;
  smi.pCode = k_compute_spv;
  VkShaderModule cmod = VK_NULL_HANDLE;
  if (vkCreateShaderModule(device, &smi, NULL, &cmod) != VK_SUCCESS)
  {
    fail = "compute shader module failed";
    goto done_device;
  }
  VkDescriptorSetLayoutBinding bind = {0};
  bind.binding = 0;
  bind.descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
  bind.descriptorCount = 1;
  bind.stageFlags = VK_SHADER_STAGE_COMPUTE_BIT;
  VkDescriptorSetLayoutCreateInfo dslci = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
  dslci.bindingCount = 1;
  dslci.pBindings = &bind;
  VkDescriptorSetLayout dsl = VK_NULL_HANDLE;
  vkCreateDescriptorSetLayout(device, &dslci, NULL, &dsl);
  VkPipelineLayoutCreateInfo plci = {VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
  plci.setLayoutCount = 1;
  plci.pSetLayouts = &dsl;
  VkPipelineLayout pl = VK_NULL_HANDLE;
  vkCreatePipelineLayout(device, &plci, NULL, &pl);
  VkComputePipelineCreateInfo cpci = {VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
  cpci.stage.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
  cpci.stage.stage = VK_SHADER_STAGE_COMPUTE_BIT;
  cpci.stage.module = cmod;
  cpci.stage.pName = "main";
  cpci.layout = pl;
  VkPipeline pipe = VK_NULL_HANDLE;
  if (vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &cpci, NULL, &pipe) != VK_SUCCESS)
  {
    fail = "compute pipeline failed";
    goto done_device;
  }
  VkDescriptorPoolSize dps = {VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 1};
  VkDescriptorPoolCreateInfo dpci = {VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
  dpci.maxSets = 1;
  dpci.poolSizeCount = 1;
  dpci.pPoolSizes = &dps;
  VkDescriptorPool pool = VK_NULL_HANDLE;
  vkCreateDescriptorPool(device, &dpci, NULL, &pool);
  VkDescriptorSetAllocateInfo dsai = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
  dsai.descriptorPool = pool;
  dsai.descriptorSetCount = 1;
  dsai.pSetLayouts = &dsl;
  VkDescriptorSet set = VK_NULL_HANDLE;
  vkAllocateDescriptorSets(device, &dsai, &set);
  VkDescriptorBufferInfo dbi = {buf, 0, VK_WHOLE_SIZE};
  VkWriteDescriptorSet wr = {VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};
  wr.dstSet = set;
  wr.dstBinding = 0;
  wr.descriptorCount = 1;
  wr.descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
  wr.pBufferInfo = &dbi;
  vkUpdateDescriptorSets(device, 1, &wr, 0, NULL);

  VkCommandPoolCreateInfo cpci_pool = {VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
  cpci_pool.queueFamilyIndex = qfam;
  cpci_pool.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
  VkCommandPool cmdpool = VK_NULL_HANDLE;
  vkCreateCommandPool(device, &cpci_pool, NULL, &cmdpool);
  VkCommandBufferAllocateInfo cbai = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
  cbai.commandPool = cmdpool;
  cbai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
  cbai.commandBufferCount = 1;
  VkCommandBuffer cmd = VK_NULL_HANDLE;
  vkAllocateCommandBuffers(device, &cbai, &cmd);
  VkCommandBufferBeginInfo begin = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  vkBeginCommandBuffer(cmd, &begin);
  vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipe);
  vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pl, 0, 1, &set, 0, NULL);
  vkCmdDispatch(cmd, count / 64, 1, 1);
  vkEndCommandBuffer(cmd);
  VkSubmitInfo si = {VK_STRUCTURE_TYPE_SUBMIT_INFO};
  si.commandBufferCount = 1;
  si.pCommandBuffers = &cmd;
  vkQueueSubmit(queue, 1, &si, VK_NULL_HANDLE);
  vkQueueWaitIdle(queue);
  uint32_t* mapped = NULL;
  vkMapMemory(device, bmem, 0, VK_WHOLE_SIZE, 0, (void**)&mapped);
  compute_ok = 1;
  for (i = 0; i < (int)count; ++i)
  {
    if (mapped[i] != (uint32_t)i * 3u + 1u)
      compute_ok = 0;
  }
  vkUnmapMemory(device, bmem);
  if (!compute_ok)
    fail = "compute result mismatch";

  /* Offscreen textured quad. */
  const uint32_t W = 64, H = 64;
  uint32_t texels[4] = {0xff0000ffu, 0xff00ff00u, 0xffff0000u, 0xffffffffu};
  VkImageCreateInfo tici = {VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
  tici.imageType = VK_IMAGE_TYPE_2D;
  tici.format = VK_FORMAT_R8G8B8A8_UNORM;
  tici.extent.width = 2;
  tici.extent.height = 2;
  tici.extent.depth = 1;
  tici.mipLevels = 1;
  tici.arrayLayers = 1;
  tici.samples = VK_SAMPLE_COUNT_1_BIT;
  tici.tiling = VK_IMAGE_TILING_LINEAR;
  tici.usage = VK_IMAGE_USAGE_SAMPLED_BIT;
  tici.initialLayout = VK_IMAGE_LAYOUT_PREINITIALIZED;
  VkImage tex = VK_NULL_HANDLE;
  vkCreateImage(device, &tici, NULL, &tex);
  VkMemoryRequirements treq;
  vkGetImageMemoryRequirements(device, tex, &treq);
  uint32_t ttype = find_memory(&memprops, treq.memoryTypeBits,
                               VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
  VkDeviceMemory tmem = VK_NULL_HANDLE;
  mai.allocationSize = treq.size;
  mai.memoryTypeIndex = ttype;
  if (ttype == UINT32_MAX || vkAllocateMemory(device, &mai, NULL, &tmem) != VK_SUCCESS)
  {
    fail = fail ? fail : "texture memory failed";
    goto done_device;
  }
  vkBindImageMemory(device, tex, tmem, 0);
  void* tmap = NULL;
  vkMapMemory(device, tmem, 0, VK_WHOLE_SIZE, 0, &tmap);
  memcpy(tmap, texels, sizeof(texels));
  vkUnmapMemory(device, tmem);

  VkImageViewCreateInfo ivci = {VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
  ivci.image = tex;
  ivci.viewType = VK_IMAGE_VIEW_TYPE_2D;
  ivci.format = VK_FORMAT_R8G8B8A8_UNORM;
  ivci.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
  ivci.subresourceRange.levelCount = 1;
  ivci.subresourceRange.layerCount = 1;
  VkImageView tview = VK_NULL_HANDLE;
  vkCreateImageView(device, &ivci, NULL, &tview);
  VkSamplerCreateInfo sci = {VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO};
  sci.magFilter = VK_FILTER_NEAREST;
  sci.minFilter = VK_FILTER_NEAREST;
  VkSampler sampler = VK_NULL_HANDLE;
  vkCreateSampler(device, &sci, NULL, &sampler);

  VkImageCreateInfo oici = tici;
  oici.tiling = VK_IMAGE_TILING_OPTIMAL;
  oici.usage = VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT;
  oici.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
  oici.extent.width = W;
  oici.extent.height = H;
  VkImage color = VK_NULL_HANDLE;
  vkCreateImage(device, &oici, NULL, &color);
  VkMemoryRequirements creq;
  vkGetImageMemoryRequirements(device, color, &creq);
  uint32_t ctype = find_memory(&memprops, creq.memoryTypeBits, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
  if (ctype == UINT32_MAX)
    ctype = find_memory(&memprops, creq.memoryTypeBits, 0);
  VkDeviceMemory cmem = VK_NULL_HANDLE;
  mai.allocationSize = creq.size;
  mai.memoryTypeIndex = ctype;
  vkAllocateMemory(device, &mai, NULL, &cmem);
  vkBindImageMemory(device, color, cmem, 0);
  VkImageViewCreateInfo cvci = ivci;
  cvci.image = color;
  VkImageView cview = VK_NULL_HANDLE;
  vkCreateImageView(device, &cvci, NULL, &cview);

  VkAttachmentDescription att = {0};
  att.format = VK_FORMAT_R8G8B8A8_UNORM;
  att.samples = VK_SAMPLE_COUNT_1_BIT;
  att.loadOp = VK_ATTACHMENT_LOAD_OP_CLEAR;
  att.storeOp = VK_ATTACHMENT_STORE_OP_STORE;
  att.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
  att.finalLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
  VkAttachmentReference ar = {0, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL};
  VkSubpassDescription sub = {0};
  sub.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS;
  sub.colorAttachmentCount = 1;
  sub.pColorAttachments = &ar;
  VkRenderPassCreateInfo rpci = {VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO};
  rpci.attachmentCount = 1;
  rpci.pAttachments = &att;
  rpci.subpassCount = 1;
  rpci.pSubpasses = &sub;
  VkRenderPass rp = VK_NULL_HANDLE;
  vkCreateRenderPass(device, &rpci, NULL, &rp);
  VkFramebufferCreateInfo fbci = {VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO};
  fbci.renderPass = rp;
  fbci.attachmentCount = 1;
  fbci.pAttachments = &cview;
  fbci.width = W;
  fbci.height = H;
  fbci.layers = 1;
  VkFramebuffer fb = VK_NULL_HANDLE;
  vkCreateFramebuffer(device, &fbci, NULL, &fb);

  VkDescriptorSetLayoutBinding sbind = {0};
  sbind.binding = 0;
  sbind.descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
  sbind.descriptorCount = 1;
  sbind.stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT;
  VkDescriptorSetLayoutCreateInfo sdslci = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
  sdslci.bindingCount = 1;
  sdslci.pBindings = &sbind;
  VkDescriptorSetLayout sdsl = VK_NULL_HANDLE;
  vkCreateDescriptorSetLayout(device, &sdslci, NULL, &sdsl);
  VkPipelineLayoutCreateInfo splci = {VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
  splci.setLayoutCount = 1;
  splci.pSetLayouts = &sdsl;
  VkPipelineLayout spl = VK_NULL_HANDLE;
  vkCreatePipelineLayout(device, &splci, NULL, &spl);

  smi.codeSize = k_quad_vert_spv_words * 4;
  smi.pCode = k_quad_vert_spv;
  VkShaderModule vs = VK_NULL_HANDLE;
  vkCreateShaderModule(device, &smi, NULL, &vs);
  smi.codeSize = k_quad_frag_spv_words * 4;
  smi.pCode = k_quad_frag_spv;
  VkShaderModule fs = VK_NULL_HANDLE;
  vkCreateShaderModule(device, &smi, NULL, &fs);
  VkPipelineShaderStageCreateInfo stages[2];
  memset(stages, 0, sizeof(stages));
  stages[0].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
  stages[0].stage = VK_SHADER_STAGE_VERTEX_BIT;
  stages[0].module = vs;
  stages[0].pName = "main";
  stages[1].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
  stages[1].stage = VK_SHADER_STAGE_FRAGMENT_BIT;
  stages[1].module = fs;
  stages[1].pName = "main";
  VkPipelineVertexInputStateCreateInfo vi = {VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO};
  VkPipelineInputAssemblyStateCreateInfo ia = {VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO};
  ia.topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST;
  VkViewport vp = {0, 0, (float)W, (float)H, 0, 1};
  VkRect2D sc = {{0, 0}, {W, H}};
  VkPipelineViewportStateCreateInfo vps = {VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO};
  vps.viewportCount = 1;
  vps.pViewports = &vp;
  vps.scissorCount = 1;
  vps.pScissors = &sc;
  VkPipelineRasterizationStateCreateInfo rs = {VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO};
  rs.polygonMode = VK_POLYGON_MODE_FILL;
  rs.cullMode = VK_CULL_MODE_NONE;
  rs.frontFace = VK_FRONT_FACE_COUNTER_CLOCKWISE;
  rs.lineWidth = 1.0f;
  VkPipelineMultisampleStateCreateInfo ms = {VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO};
  ms.rasterizationSamples = VK_SAMPLE_COUNT_1_BIT;
  VkPipelineColorBlendAttachmentState cba;
  memset(&cba, 0, sizeof(cba));
  cba.colorWriteMask = 0xf;
  VkPipelineColorBlendStateCreateInfo cb = {VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO};
  cb.attachmentCount = 1;
  cb.pAttachments = &cba;
  VkGraphicsPipelineCreateInfo gpci = {VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO};
  gpci.stageCount = 2;
  gpci.pStages = stages;
  gpci.pVertexInputState = &vi;
  gpci.pInputAssemblyState = &ia;
  gpci.pViewportState = &vps;
  gpci.pRasterizationState = &rs;
  gpci.pMultisampleState = &ms;
  gpci.pColorBlendState = &cb;
  gpci.layout = spl;
  gpci.renderPass = rp;
  VkPipeline gp = VK_NULL_HANDLE;
  if (vkCreateGraphicsPipelines(device, VK_NULL_HANDLE, 1, &gpci, NULL, &gp) != VK_SUCCESS)
  {
    fail = fail ? fail : "graphics pipeline failed";
    goto done_device;
  }

  VkDescriptorPoolSize sdps = {VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, 1};
  VkDescriptorPoolCreateInfo sdpci = {VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
  sdpci.maxSets = 1;
  sdpci.poolSizeCount = 1;
  sdpci.pPoolSizes = &sdps;
  VkDescriptorPool spool = VK_NULL_HANDLE;
  vkCreateDescriptorPool(device, &sdpci, NULL, &spool);
  VkDescriptorSetAllocateInfo sdsai = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
  sdsai.descriptorPool = spool;
  sdsai.descriptorSetCount = 1;
  sdsai.pSetLayouts = &sdsl;
  VkDescriptorSet sset = VK_NULL_HANDLE;
  vkAllocateDescriptorSets(device, &sdsai, &sset);
  VkDescriptorImageInfo dii = {sampler, tview, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL};
  VkWriteDescriptorSet swr = {VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};
  swr.dstSet = sset;
  swr.descriptorCount = 1;
  swr.descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
  swr.pImageInfo = &dii;
  vkUpdateDescriptorSets(device, 1, &swr, 0, NULL);

  VkBufferCreateInfo rbci = {VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
  rbci.size = W * H * 4;
  rbci.usage = VK_BUFFER_USAGE_TRANSFER_DST_BIT;
  VkBuffer rbuf = VK_NULL_HANDLE;
  vkCreateBuffer(device, &rbci, NULL, &rbuf);
  VkMemoryRequirements rreq;
  vkGetBufferMemoryRequirements(device, rbuf, &rreq);
  uint32_t rtype = find_memory(&memprops, rreq.memoryTypeBits,
                               VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
  VkDeviceMemory rmem = VK_NULL_HANDLE;
  mai.allocationSize = rreq.size;
  mai.memoryTypeIndex = rtype;
  vkAllocateMemory(device, &mai, NULL, &rmem);
  vkBindBufferMemory(device, rbuf, rmem, 0);

  vkBeginCommandBuffer(cmd, &begin);
  VkImageMemoryBarrier tb = {VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER};
  tb.srcAccessMask = VK_ACCESS_HOST_WRITE_BIT;
  tb.dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
  tb.oldLayout = VK_IMAGE_LAYOUT_PREINITIALIZED;
  tb.newLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
  tb.srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
  tb.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
  tb.image = tex;
  tb.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
  tb.subresourceRange.levelCount = 1;
  tb.subresourceRange.layerCount = 1;
  vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_HOST_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, 0, 0, NULL, 0,
                       NULL, 1, &tb);
  VkClearValue clear;
  memset(&clear, 0, sizeof(clear));
  VkRenderPassBeginInfo rpbi = {VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO};
  rpbi.renderPass = rp;
  rpbi.framebuffer = fb;
  rpbi.renderArea.extent.width = W;
  rpbi.renderArea.extent.height = H;
  rpbi.clearValueCount = 1;
  rpbi.pClearValues = &clear;
  vkCmdBeginRenderPass(cmd, &rpbi, VK_SUBPASS_CONTENTS_INLINE);
  vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, gp);
  vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, spl, 0, 1, &sset, 0, NULL);
  vkCmdDraw(cmd, 3, 1, 0, 0);
  vkCmdEndRenderPass(cmd);
  VkBufferImageCopy copy;
  memset(&copy, 0, sizeof(copy));
  copy.imageSubresource.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
  copy.imageSubresource.layerCount = 1;
  copy.imageExtent.width = W;
  copy.imageExtent.height = H;
  copy.imageExtent.depth = 1;
  vkCmdCopyImageToBuffer(cmd, color, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, rbuf, 1, &copy);
  vkEndCommandBuffer(cmd);
  vkQueueSubmit(queue, 1, &si, VK_NULL_HANDLE);
  vkQueueWaitIdle(queue);
  uint8_t* pixels = NULL;
  vkMapMemory(device, rmem, 0, VK_WHOLE_SIZE, 0, (void**)&pixels);
  draw_sum = checksum_bytes(pixels, W * H * 4);
  draw_ok = draw_sum != 0;
  /* A blank clear would still checksum. Require more than one distinct pixel. */
  {
    uint32_t first = ((uint32_t*)pixels)[0];
    int varied = 0;
    uint32_t n;
    for (n = 1; n < W * H; ++n)
    {
      if (((uint32_t*)pixels)[n] != first)
        varied = 1;
    }
    if (!varied)
    {
      draw_ok = 0;
      fail = fail ? fail : "offscreen quad was a single color";
    }
  }
  vkUnmapMemory(device, rmem);

  if (want_present)
  {
    present_note = "VK_KHR_display presentation is not opened by this smoke test; minarch owns the framebuffer";
    present_ok = 0;
  }

  if (soak > 0)
  {
    time_t start = time(NULL);
    while ((int)(time(NULL) - start) < soak)
    {
      vkQueueSubmit(queue, 1, &si, VK_NULL_HANDLE);
      vkQueueWaitIdle(queue);
      soak_frames++;
    }
  }

  printf("{\"ok\":%s,\"device\":\"%s\",\"api\":\"%s\",\"driver_version\":%u,\"vendor\":%u,"
         "\"software\":%s,\"compute_ok\":%s,\"draw_ok\":%s,\"draw_checksum\":\"%08x\","
         "\"present_requested\":%s,\"present_ok\":%s,\"present_note\":\"%s\",\"soak_seconds\":%d,"
         "\"soak_frames\":%d,\"error\":%s%s%s}\n",
         (!fail && compute_ok && draw_ok) ? "true" : "false", device_name, api, driver_version, vendor,
         software ? "true" : "false", compute_ok ? "true" : "false", draw_ok ? "true" : "false", draw_sum,
         want_present ? "true" : "false", present_ok ? "true" : "false", present_note, soak, soak_frames,
         fail ? "\"" : "", fail ? fail : "null", fail ? "\"" : "");

  vkDestroyDevice(device, NULL);
  vkDestroyInstance(instance, NULL);
  return (!fail && compute_ok && draw_ok) ? 0 : 1;

done_device:
  printf("{\"ok\":false,\"device\":\"%s\",\"error\":\"%s\"}\n", device_name, fail ? fail : "device setup failed");
  if (device)
    vkDestroyDevice(device, NULL);
done_instance:
  if (!device)
    printf("{\"ok\":false,\"error\":\"%s\"}\n", fail ? fail : "setup failed");
  vkDestroyInstance(instance, NULL);
  return 1;
}
