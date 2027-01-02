# PNGC benchmark runner

External runner for the H700 Dolphin core and PurMark GameCube. It does not
link against Dolphin.

Authoritative result: SAME RUN CHECK `DF72F8B4` and measured wall-clock. The
DOL internal score is ignored. See `../PURMARK.md`.

## Mock (no core, no handheld)

```
python3 pngc_bench.py mock --out /tmp/pngc-mock --reps 5 --warmup 1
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

Comparison mode toggles one core option at a time against a baseline:

```
python3 pngc_bench.py compare --option dolphin_run_ahead ...same paths...
```

`diagnostic` writes a TODO and does not collect extra traces.

Sysfs values that cannot be read are reported as `unavailable`.
