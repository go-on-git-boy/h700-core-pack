# Emulator test environment for the PNGC aarch64 cores.
# Not a handheld image. lavapipe and llvmpipe are allowed only when the
# harness sets PNGC_ALLOW_SOFTWARE_GPU=1.
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc g++ gcc-aarch64-linux-gnu g++-aarch64-linux-gnu \
    qemu-user-static cmake ninja-build pkg-config git ca-certificates \
    python3 libegl-dev libgles-dev libvulkan-dev mesa-vulkan-drivers \
    libgl1-mesa-dri libegl1 libgles2 \
    && rm -rf /var/lib/apt/lists/*
# aarch64 runtime for qemu-user. The host packages above are amd64.
RUN dpkg --add-architecture arm64 \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
      libc6:arm64 libstdc++6:arm64 libgcc-s1:arm64 \
      libegl1:arm64 libgles2:arm64 libgl1-mesa-dri:arm64 libgbm1:arm64 \
      mesa-vulkan-drivers:arm64 libvulkan1:arm64 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
CMD ["sh", "test/emu/run_all.sh", "/tmp/pngc-emu-out"]
