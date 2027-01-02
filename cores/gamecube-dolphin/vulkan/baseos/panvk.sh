#!/bin/sh
# BaseOS 2 PanVK recipe. Intended to be copied to v2/graphics/panvk.sh
# on branch feature/mainline-kernel.
#
# The device log ships Mesa 26.2.5 Gallium and no Vulkan loader. This recipe
# builds PanVK from that same Mesa 26.2.5 and the Khronos loader into an
# isolated prefix. It does not replace libEGL, libGLESv2, libgbm, or libgallium.
#
# This file is the pack's copy of that recipe. The matching rootfs hook is
# baseos-panvk.patch. Neither file has been run inside the BaseOS Docker build.
set -eu
echo "Use cores/gamecube-dolphin/vulkan/build-panvk.sh to produce the prefix."
echo "Then apply vulkan/baseos/baseos-panvk.patch to a BaseOS feature/mainline-kernel checkout"
echo "and point PANVK_RUNTIME at that prefix before python3 v2/os/build.py root."
