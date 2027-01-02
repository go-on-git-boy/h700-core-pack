# Emulator test harness

This runs the aarch64 cores off the handheld. It is not a device measurement.

## Native arm64 Linux

```
cc -O2 test/emu/pngc_emu_host.c -ldl -o /tmp/pngc_emu_host
PNGC_ALLOW_SOFTWARE_GPU=1 /tmp/pngc_emu_host out/dolphin_libretro.so \
  "/path/GameCube Benchmark.dol" /tmp/pngc-emu 120
```

## qemu-user on amd64

Install `qemu-user-static` and an aarch64 sysroot with libc, libEGL, libGLESv2, and Mesa.
Then:

```
aarch64-linux-gnu-gcc -O2 test/emu/pngc_emu_host.c -ldl -o /tmp/pngc_emu_host
qemu-aarch64-static -L /tmp/aarch64-sysroot /tmp/pngc_emu_host \
  /tmp/pngc-gles-out/dolphin_libretro.so \
  "/tmp/purmark-dol/GameCube Benchmark.dol" /tmp/pngc-emu 120 /tmp/pngc-emu
```

The host refuses a Vulkan HW context, so the Vulkan core uses the GLES bridge.
`PNGC_ALLOW_SOFTWARE_GPU=1` lets lavapipe through and prints a warning. Leave it unset on the handheld.

## All checks

```
sh test/emu/run_all.sh /tmp/pngc-emu-out
```

That runs the host unit tests, the runner tests, the Vulkan smoke test when it is built,
an opt-matrix mock, and both cores. The summary is `summary.txt`.

## Container

```
docker build -f test/emu/Dockerfile -t pngc-emu .
docker run --rm -v "$PWD":/src -w /src pngc-emu
```

Podman uses the same Dockerfile.
