# PNGC benchmark runner

External runner for the H700 Dolphin core and PurMark GameCube. It does not
link against Dolphin.

Authoritative result: SAME RUN CHECK `DF72F8B4` and measured wall-clock. The
DOL internal score is ignored. See `../PURMARK.md`.

## Mock (no core, no handheld)

```
python3 pngc_bench.py mock --out /tmp/pngc-mock --reps 5 --warmup 1
python3 pngc_bench.py diagnostic --mock-dol --out /tmp/pngc-diag --reps 5
python3 pngc_bench.py compare --mock-dol --out /tmp/pngc-compare --reps 5
python3 pngc_bench.py combo --mock-dol --out /tmp/pngc-combo --reps 5
python3 pngc_bench.py report --input /tmp/pngc-mock/pngc-benchmark.json --out /tmp/pngc-mock
python3 test_runner.py
```

## Live run

Needs RetroArch, the built core, Dolphin `Sys`, and the PurMark DOL.

```
python3 pngc_bench.py standard \
  --dol "/path/GameCube Benchmark.dol" \
  --core /path/dolphin_libretro.so \
  --retroarch retroarch \
  --checksum DF72F8B4 \
  --out ./out-standard \
  --reps 5 --warmup 1
```

`--checksum` is required for a valid live run unless the frontend log contains
`DF72F8B4`. A wrong or missing checksum invalidates the run.

Comparison mode toggles every PNGC option listed in `AUDIT.md`, one at a time,
with at least 5 repetitions after warm-up. It reports median and p95/p99
deltas and a Mann-Whitney / bootstrap noise check.

```
python3 pngc_bench.py compare --dol DOL --core CORE --checksum DF72F8B4 --out ./out-compare
```

`combo` tests pairwise and chosen combinations, including FIFO batching,
`skip_draw_wait` and `run_ahead`.

`diagnostic` runs with `PNGC_BENCH=deep`, or ingests a deep JSON with
`--bench-json`, and writes a bottleneck map: time share, hot JIT blocks, FIFO
stalls, and translate vs execute.

`report` turns a results JSON into Markdown for Runs, Faults, Speed, Stutter,
Battery and Accuracy, plus a gaming-readiness label.

`vulkan` compares the GLES core `dolphin_libretro.so` with the separate file `dolphin_vulkan_libretro.so`. Mock mode needs no core:

```
python3 pngc_bench.py vulkan --mock-dol --out /tmp/pngc-vk --reps 5 --warmup 1
```

A live compare needs `--core`, `--vulkan-core`, and the same checksum rules. A faster Vulkan number is not claimed by the runner.

`pngc_device.sh` is the RG35XX SP launcher. It is POSIX sh.

Sysfs values that cannot be read are reported as `unavailable`.
No handheld measurement is claimed by mock output.
