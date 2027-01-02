#!/usr/bin/env python3
"""External PNGC / PurMark runner. Does not link against Dolphin.

Authoritative result: SAME RUN CHECK DF72F8B4 plus measured wall-clock.
The DOL internal score is ignored (see PURMARK.md).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import random
import statistics
import subprocess
import sys
import time
from pathlib import Path

EXPECTED_CHECKSUM = "DF72F8B4"
EXPECTED_DOL_SHA256 = "05ded90245b755bd8c8939006019cd8be810ef7d20d903844ae588909741f609"
EXPECTED_DOL_VERSION_TEXT = "VERSION 2"
FULL_SPEED_SECONDS = 42.0
TARGET_HZ = 60.0
FULL_SPEED_PICS = 58.0
STUTTER_P99_MS = 25.0
STUTTER_LONGEST_MS = 50.0

# Every PNGC option named in AUDIT.md.
AUDIT_OPTIONS = {
    "dolphin_run_ahead": {"default": "disabled", "toggle": "enabled"},
    "dolphin_reorder_code": {"default": "disabled", "toggle": "enabled"},
    "dolphin_known_copy_hash": {"default": "disabled", "toggle": "enabled"},
    "dolphin_fast_float_moves": {"default": "enabled", "toggle": "disabled"},
    "dolphin_translate_loops": {"default": "disabled", "toggle": "enabled"},
    "dolphin_fast_routines": {"default": "disabled", "toggle": "enabled"},
    "dolphin_skip_draw_wait": {"default": "disabled", "toggle": "enabled"},
    "dolphin_auto_cpu_clock": {"default": "disabled", "toggle": "enabled"},
    "dolphin_fifo_batches": {"default": "enabled", "toggle": "disabled"},
    "dolphin_wait_log": {"default": "disabled", "toggle": "enabled"},
    "dolphin_thread_places": {"default": "disabled", "toggle": "all"},
    "dolphin_bench": {"default": "disabled", "toggle": "enabled"},
}

COMPARE_OPTIONS = list(AUDIT_OPTIONS)

COMBO_FOCUS = [
    "dolphin_fifo_batches",
    "dolphin_skip_draw_wait",
    "dolphin_run_ahead",
]


def unavailable(value):
    return "unavailable" if value is None else value


def read_text(path: Path):
    try:
        return path.read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        return None


def read_proc_stat() -> dict:
    """Per-CPU counters from /proc/stat. Missing stays unavailable."""
    path = Path("/proc/stat")
    text = read_text(path)
    if not text:
        return {"status": "unavailable"}
    cpus = {}
    for line in text.splitlines():
        if not line.startswith("cpu"):
            break
        parts = line.split()
        name = parts[0]
        nums = [int(x) for x in parts[1:] if x.isdigit()]
        if len(nums) < 4:
            continue
        idle = nums[3] + (nums[4] if len(nums) > 4 else 0)
        total = sum(nums)
        cpus[name] = {"total": total, "idle": idle, "busy": total - idle}
    return cpus or {"status": "unavailable"}


def cpu_busy_delta(before: dict, after: dict) -> dict:
    if before.get("status") == "unavailable" or after.get("status") == "unavailable":
        return {"status": "unavailable"}
    out = {}
    for name, start in before.items():
        end = after.get(name)
        if not isinstance(start, dict) or not isinstance(end, dict):
            continue
        dt = end["total"] - start["total"]
        db = end["busy"] - start["busy"]
        out[name] = round(100.0 * db / dt, 2) if dt > 0 else "unavailable"
    return out or {"status": "unavailable"}


def read_sysfs():
    """CPU freq, temperature, power source. Missing nodes stay 'unavailable'."""
    freq = None
    for p in (
        Path("/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq"),
        Path("/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_cur_freq"),
    ):
        raw = read_text(p)
        if raw and raw.isdigit():
            freq = int(raw)
            break

    temps = []
    thermal = Path("/sys/class/thermal")
    if thermal.is_dir():
        for zone in sorted(thermal.glob("thermal_zone*")):
            raw = read_text(zone / "temp")
            name = read_text(zone / "type") or zone.name
            if raw and (raw.isdigit() or (raw.startswith("-") and raw[1:].isdigit())):
                temps.append({"zone": name, "millicelsius": int(raw)})

    power = None
    supplies = Path("/sys/class/power_supply")
    if supplies.is_dir():
        online = []
        for supply in sorted(supplies.iterdir()):
            status = read_text(supply / "status")
            on = read_text(supply / "online")
            kind = read_text(supply / "type") or supply.name
            if on == "1" or (status and status.lower() in ("charging", "full", "discharging")):
                online.append({"name": supply.name, "type": kind, "status": status, "online": on})
        if online:
            power = online

    return {
        "cpu_freq_khz": unavailable(freq),
        "temperatures": temps if temps else "unavailable",
        "power_source": unavailable(power),
        "proc_stat": read_proc_stat(),
    }


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def inspect_dol(path: Path) -> dict:
    data = path.read_bytes()
    text = data.decode("latin1", errors="ignore")
    version_text = None
    if "VERSION 2" in text:
        version_text = "VERSION 2"
    elif "VERSION 3" in text:
        version_text = "VERSION 3"
    elif "VERSION 1" in text:
        version_text = "VERSION 1"
    return {
        "path": str(path),
        "size": path.stat().st_size,
        "sha256": sha256_file(path),
        "sha256_matches_shipped_v2": sha256_file(path) == EXPECTED_DOL_SHA256,
        "version_text": version_text or "unavailable",
        "has_same_run_check_label": "SAME RUN CHECK" in text,
        "has_gamecube_label": "GAMECUBE" in text,
    }


def percentile(sorted_vals, p):
    if not sorted_vals:
        return None
    if len(sorted_vals) == 1:
        return sorted_vals[0]
    k = (len(sorted_vals) - 1) * p
    lo = math.floor(k)
    hi = math.ceil(k)
    if lo == hi:
        return sorted_vals[lo]
    return sorted_vals[lo] * (hi - k) + sorted_vals[hi] * (k - lo)


def summarize_frames(frame_ns):
    if not frame_ns:
        return {
            "count": 0,
            "median_ns": None,
            "p95_ns": None,
            "p99_ns": None,
            "longest_ns": None,
        }
    vals = sorted(frame_ns)
    return {
        "count": len(vals),
        "median_ns": percentile(vals, 0.50),
        "p95_ns": percentile(vals, 0.95),
        "p99_ns": percentile(vals, 0.99),
        "longest_ns": vals[-1],
        "median_ms": percentile(vals, 0.50) / 1e6,
        "p95_ms": percentile(vals, 0.95) / 1e6,
        "p99_ms": percentile(vals, 0.99) / 1e6,
        "longest_ms": vals[-1] / 1e6,
    }


def load_bench_json(path: Path):
    if not path.is_file():
        return None
    with path.open(encoding="utf-8") as f:
        return json.load(f)


def frames_from_bench(doc) -> list:
    if not doc:
        return []
    out = []
    for s in doc.get("samples") or []:
        ns = s.get("frame_ns")
        if isinstance(ns, (int, float)) and ns > 0:
            out.append(float(ns))
    return out


def validate_checksum(checksum: str | None) -> dict:
    got = (checksum or "").strip().upper()
    ok = got == EXPECTED_CHECKSUM
    return {
        "expected": EXPECTED_CHECKSUM,
        "got": got or "unavailable",
        "ok": ok,
        "invalidates_run": not ok,
    }


def git_id(repo: Path) -> str:
    try:
        return subprocess.check_output(
            ["git", "-C", str(repo), "rev-parse", "HEAD"], text=True
        ).strip()
    except (OSError, subprocess.CalledProcessError):
        return "unavailable"


def file_sha256_or_unavailable(path: Path | None) -> str:
    if path and path.is_file():
        return sha256_file(path)
    return "unavailable"


def mann_whitney_p(a, b):
    """Two-sided Mann-Whitney p-value, normal approximation. None if too small."""
    n1, n2 = len(a), len(b)
    if n1 < 1 or n2 < 1:
        return None
    ranked = sorted([(v, 0) for v in a] + [(v, 1) for v in b], key=lambda t: t[0])
    ranks = [0.0] * len(ranked)
    i = 0
    while i < len(ranked):
        j = i
        while j + 1 < len(ranked) and ranked[j + 1][0] == ranked[i][0]:
            j += 1
        avg = (i + j + 2) / 2.0
        for k in range(i, j + 1):
            ranks[k] = avg
        i = j + 1
    r1 = sum(rank for rank, item in zip(ranks, ranked) if item[1] == 0)
    u1 = r1 - n1 * (n1 + 1) / 2.0
    mu = n1 * n2 / 2.0
    sigma = math.sqrt(n1 * n2 * (n1 + n2 + 1) / 12.0)
    if sigma == 0:
        return 1.0
    z = (u1 - mu) / sigma
    return math.erfc(abs(z) / math.sqrt(2.0))


def bootstrap_median_delta(base, other, draws=800, seed=1):
    if not base or not other:
        return {"low": None, "high": None, "median": None}
    rng = random.Random(seed)
    deltas = []
    for _ in range(draws):
        sb = [base[rng.randrange(len(base))] for _ in range(len(base))]
        so = [other[rng.randrange(len(other))] for _ in range(len(other))]
        deltas.append(statistics.median(so) - statistics.median(sb))
    deltas.sort()
    return {
        "low": percentile(deltas, 0.025),
        "high": percentile(deltas, 0.975),
        "median": statistics.median(deltas),
    }


def noise_check(base_walls, other_walls, base_p99, other_p99):
    p = mann_whitney_p(base_walls, other_walls)
    ci = bootstrap_median_delta(base_walls, other_walls)
    significant = False
    if p is not None and p < 0.05:
        significant = True
    if ci["low"] is not None and ci["high"] is not None and (ci["high"] < 0 or ci["low"] > 0):
        significant = True
    p99_delta = None
    if base_p99 is not None and other_p99 is not None:
        p99_delta = other_p99 - base_p99
    return {
        "mann_whitney_p": p,
        "bootstrap_median_wall_delta": ci,
        "p99_delta_ns": p99_delta,
        "significant": significant,
        "note": "significant if Mann-Whitney p<0.05 or the bootstrap 95% CI of the median wall delta excludes 0",
    }


def mock_deep_bench(rep: int, option_overrides: dict | None = None) -> dict:
    light = mock_run(rep, option_overrides)["bench"]
    light["mode"] = "deep"
    light["deep"] = {
        "jit_cache_hits": 120000,
        "jit_cache_misses": 800,
        "jit_invalidations": 40,
        "jit_flushes": 2,
        "jit_unique_blocks": 900,
        "sample_every_blocks": 64,
        "hottest_blocks": [
            {
                "addr": "0x80003100",
                "execs": 50000,
                "sampled_ns": 8000000,
                "samples": 700,
                "translate_ns": 120000,
                "translate_count": 1,
                "guest_insts": 24,
                "host_bytes": 192,
            },
            {
                "addr": "0x80004000",
                "execs": 20000,
                "sampled_ns": 3000000,
                "samples": 280,
                "translate_ns": 90000,
                "translate_count": 1,
                "guest_insts": 16,
                "host_bytes": 128,
            },
        ],
        "helpers": {
            "slow_read": {"count": 120, "ns": 400000},
            "slow_write": {"count": 80, "ns": 250000},
            "interp_fallback": {"count": 12, "ns": 90000},
            "exception_check": {"count": 30, "ns": 60000},
            "float_convert": {"count": 0, "ns": 0},
        },
        "gfx_stages": {
            "vertex_load": {"count": 400, "ns": 2000000},
            "gx_decode": {"count": 200, "ns": 1500000},
            "texture_decode": {"count": 8, "ns": 300000},
            "efb_copy": {"count": 2, "ns": 200000},
            "xfb_copy": {"count": 120, "ns": 900000},
            "submit": {"count": 400, "ns": 1800000},
        },
        "fifo_events": {"capacity": 8192, "used": 400, "overflow": 0, "stalls": 3},
        "memory": {"copy_bytes": 4800000, "copy_calls": 20000, "alloc_bytes": 65536, "alloc_calls": 2},
        "threads": {
            "cpu": {"cpu_ns": 1800000000, "wall_ns": 2400000000, "wait_ns": 600000000},
            "gpu": {"cpu_ns": 900000000, "wall_ns": 2400000000, "wait_ns": 1500000000},
        },
        "overhead": {
            "counter_increments": 240000,
            "increments_per_field": 2000.0,
            "calib_ns_per_increment": 3,
        },
    }
    return light


def mock_run(rep: int, option_overrides: dict | None = None) -> dict:
    """Deterministic fake instrumentation for runner tests. Not a device result."""
    frames = []
    base = 23_800_000 + (rep % 3) * 50_000
    opts = option_overrides or {}
    if opts.get("dolphin_run_ahead") == "enabled":
        base -= 400_000
    if opts.get("dolphin_skip_draw_wait") == "enabled":
        base -= 150_000
    if opts.get("dolphin_fifo_batches") == "disabled":
        base += 250_000
    for i in range(120):
        frames.append(base + (i % 7) * 80_000)
    samples = []
    t = 0
    underruns = 0
    for i, fr in enumerate(frames):
        t += fr
        late = 1 if fr > 25_000_000 else 0
        samples.append(
            {
                "field": i + 1,
                "wall_ns": t,
                "frame_ns": fr,
                "cpu_ns": int(fr * 0.72),
                "gpu_ns": int(fr * 0.40),
                "audio_ns": int(fr * 0.04),
                "main_ns": int(fr * 0.45),
                "jit_blocks": 8000,
                "jit_guest_insts": 120000,
                "jit_host_insts": 180000,
                "jit_host_bytes": 720000,
                "jit_translate_ns": 20000,
                "jit_execute_ns": int(fr * 0.55),
                "fifo_bytes": 48000,
                "fifo_batches": 200,
                "fifo_producer_wait_ns": 100000,
                "fifo_consumer_wait_ns": 80000,
                "gx_draws": 350,
                "gx_tex_uploads": 2,
                "gx_submit_ns": int(fr * 0.18),
                "gpu_timer_ns": 0,
                "gpu_proxy_ns": int(fr * 0.38),
                "gpu_time_kind": "proxy_gpu_thread_cpu",
                "audio_mix_ns": int(fr * 0.03),
                "audio_underruns": underruns,
                "late": late,
            }
        )
    wall_s = t / 1e9
    bench = {
        "format": "pngc-bench-v1",
        "mode": "light",
        "instrumentation": True,
        "gpu_time_kind": "proxy_gpu_thread_cpu",
        "fields": len(frames),
        "late_fields": sum(s["late"] for s in samples),
        "samples": samples,
        "mock": True,
    }
    return {
        "checksum": EXPECTED_CHECKSUM,
        "wall_seconds": wall_s,
        "pictures_per_sec": len(frames) / wall_s,
        "bench": bench,
        "options": opts,
        "returncode": 0,
    }


def write_core_options(path: Path, extra_opts: dict):
    lines = []
    for key, value in sorted(extra_opts.items()):
        lines.append(f'{key} = "{value}"')
    path.write_text("\n".join(lines) + ("\n" if lines else ""), encoding="utf-8")


def write_override_file(path: Path, extra_opts: dict, checksum_out: Path, bench_out: Path):
    lines = [
        "# PNGC override file. Frontend-independent.",
        "dolphin_bench=enabled",
        "PNGC_AUTO_EXIT=1",
        f"PNGC_CHECKSUM_OUT={checksum_out}",
        f"PNGC_BENCH_OUT={bench_out}",
        "dolphin_reorder_code=disabled",
        "dolphin_thread_places=disabled",
        "dolphin_known_copy_hash=disabled",
        "dolphin_fast_routines=disabled",
        "dolphin_translate_loops=disabled",
        "dolphin_fast_float_moves=enabled",
        "dolphin_fifo_batches=enabled",
        "dolphin_run_ahead=disabled",
        "dolphin_skip_draw_wait=disabled",
    ]
    for key, value in sorted(extra_opts.items()):
        lines.append(f"{key}={value}")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def thermal_gate(max_mc: int = 70000, wait_s: int = 90) -> dict:
    """Wait until every readable thermal zone is at or below max_mc. Missing stays unavailable."""
    thermal = Path("/sys/class/thermal")
    if not thermal.is_dir():
        return {"status": "unavailable", "temp_mc": "unavailable", "waited_s": 0}
    waited = 0
    last = None
    while waited <= wait_s:
        temps = []
        for zone in sorted(thermal.glob("thermal_zone*")):
            raw = read_text(zone / "temp")
            if raw and raw.lstrip("-").isdigit():
                temps.append(int(raw))
        if not temps:
            return {"status": "unavailable", "temp_mc": "unavailable", "waited_s": waited}
        last = max(temps)
        if last <= max_mc:
            return {"status": "ok", "temp_mc": last, "waited_s": waited}
        time.sleep(2)
        waited += 2
    return {"status": "timeout", "temp_mc": last if last is not None else "unavailable", "waited_s": waited}


def read_checksum_file(path: Path) -> str:
    text = read_text(path)
    return (text or "").strip().upper()


OPT_MATRIX = [
    ("baseline", {}),
    ("reorder", {"dolphin_reorder_code": "enabled"}),
    ("thread_game", {"dolphin_thread_places": "game"}),
    ("thread_all", {"dolphin_thread_places": "all"}),
    ("thread_cpu3", {"dolphin_thread_places": "cpu3"}),
    ("thread_split", {"dolphin_thread_places": "split"}),
    ("thread_audio0", {"dolphin_thread_places": "audio0"}),
    ("known_copy", {"dolphin_known_copy_hash": "enabled"}),
    ("fast_routines", {"dolphin_fast_routines": "enabled"}),
    ("translate_loops", {"dolphin_translate_loops": "enabled"}),
    ("fast_float_off", {"dolphin_fast_float_moves": "disabled"}),
    ("fifo_off", {"dolphin_fifo_batches": "disabled"}),
    ("run_ahead", {"dolphin_run_ahead": "enabled"}),
    ("skip_draw_wait", {"dolphin_skip_draw_wait": "enabled"}),
    (
        "handheld-three",
        {
            "dolphin_run_ahead": "enabled",
            "dolphin_reorder_code": "enabled",
            "dolphin_known_copy_hash": "enabled",
        },
    ),
]


def sd_root() -> Path | None:
    env = os.environ.get("SDCARD_PATH")
    candidates = []
    if env:
        candidates.append(Path(env))
    candidates.extend([Path("/mnt/SDCARD"), Path("/mnt/sdcard")])
    for root in candidates:
        loader = root / ".userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1"
        if loader.is_file():
            return root
    for root in candidates:
        if root.is_dir():
            return root
    return None


def minarch_command(args, dol: Path) -> list[str]:
    """Launch minarch the way the handheld firmware does."""
    root = sd_root()
    if root is not None:
        loader = root / ".userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1"
        minarch = root / ".system/h700/bin/minarch.elf"
        if loader.is_file() and minarch.is_file():
            libpath = (
                f"{root}/.userdata/shared/runtime/glibc-2.39:"
                f"{root}/.system/h700/lib:"
                "/usr/lib:/usr/lib/aarch64-linux-gnu:/lib/aarch64-linux-gnu"
            )
            return [
                str(loader),
                "--argv0",
                "minarch.elf",
                "--library-path",
                libpath,
                str(minarch),
                str(args.core),
                str(dol),
            ]
    return [getattr(args, "minarch", "minarch.elf"), str(args.core), str(dol)]


def run_retroarch(args, dol: Path, bench_out: Path, extra_opts: dict) -> dict:
    env = os.environ.copy()
    if getattr(args, "deep", False):
        env["PNGC_BENCH"] = "deep"
    else:
        env["PNGC_BENCH"] = "1" if args.instrumentation else "0"
    env["PNGC_BENCH_OUT"] = str(bench_out)
    env["PNGC_BENCH_TRACE"] = str(bench_out.with_suffix(".trace.json"))
    checksum_path = bench_out.with_suffix(".checksum")
    override_path = bench_out.with_suffix(".override.cfg")
    write_override_file(override_path, extra_opts, checksum_path, bench_out)
    env["PNGC_OVERRIDE_FILE"] = str(override_path)
    env["PNGC_CHECKSUM_OUT"] = str(checksum_path)
    env["PNGC_AUTO_EXIT"] = "1"
    env["PNGC_FRAME_HASH_OUT"] = str(bench_out) + ".frame-hash.txt"
    if getattr(args, "window_seconds", 0):
        env["PNGC_WINDOW_SECONDS"] = str(args.window_seconds)
    frontend = getattr(args, "frontend", "retroarch") or "retroarch"
    cmd = []
    if frontend == "retroarch":
        cmd = [args.retroarch, "-L", str(args.core), str(dol)]
        if args.retroarch_config:
            cmd.extend(["-c", args.retroarch_config])
        if extra_opts:
            opt_path = bench_out.with_suffix(".opts.cfg")
            write_core_options(opt_path, extra_opts)
            cmd.extend(["--appendconfig", str(opt_path)])
    elif frontend == "minarch":
        cmd = minarch_command(args, dol)
    elif frontend == "host":
        host = getattr(args, "host", "") or "pngc_host"
        cmd = [host, str(args.core), str(dol), str(bench_out.with_suffix("")), "240"]
    else:
        raise ValueError(f"unknown frontend {frontend}")
    gate = thermal_gate()
    before = read_sysfs()
    t0 = time.monotonic()
    proc = subprocess.run(cmd, env=env, capture_output=True, text=True)
    wall = time.monotonic() - t0
    after = read_sysfs()
    log = (proc.stdout or "") + "\n" + (proc.stderr or "")
    checksum = args.checksum or read_checksum_file(checksum_path)
    if not checksum and EXPECTED_CHECKSUM in log.upper():
        checksum = EXPECTED_CHECKSUM
    bench = load_bench_json(bench_out)
    frames = frames_from_bench(bench)
    pics = None
    if frames:
        pics = len(frames) / wall if wall > 0 else None
    sidecar = None
    side_path = Path(str(bench_out) + ".opt.json")
    env_side = os.environ.get("PNGC_OPT_OUT")
    if env_side and Path(env_side).is_file():
        sidecar = load_bench_json(Path(env_side))
    elif side_path.is_file():
        sidecar = load_bench_json(side_path)
    return {
        "returncode": proc.returncode,
        "checksum": checksum,
        "wall_seconds": wall,
        "pictures_per_sec": pics,
        "bench": bench,
        "opt": sidecar,
        "thermal_gate": gate,
        "frontend": frontend,
        "log_tail": log[-4000:],
        "options": extra_opts,
        "sysfs_before": before,
        "sysfs_after": after,
        "cpu_busy_percent": cpu_busy_delta(before.get("proc_stat") or {}, after.get("proc_stat") or {}),
        "frame_hash_file": str(Path(str(bench_out) + ".frame-hash.txt")),
    }


def one_summary(run: dict) -> dict:
    frames = frames_from_bench(run.get("bench"))
    check = validate_checksum(run.get("checksum"))
    wall = run.get("wall_seconds")
    speed = None
    if wall and wall > 0:
        speed = FULL_SPEED_SECONDS / wall
    return {
        "valid": check["ok"] and run.get("returncode", 0) == 0,
        "checksum": check,
        "wall_seconds": wall,
        "speed_vs_42s": speed,
        "pictures_per_sec": run.get("pictures_per_sec"),
        "frames": summarize_frames(frames),
        "gpu_time_kind": (run.get("bench") or {}).get("gpu_time_kind", "unavailable"),
        "instrumentation": bool(run.get("bench")),
        "late_fields": (run.get("bench") or {}).get("late_fields"),
        "audio_underruns": sum(
            int(s.get("audio_underruns") or 0) for s in ((run.get("bench") or {}).get("samples") or [])
        ),
        "input_to_present_frames": (run.get("opt") or {}).get("input_to_present_frames"),
        "thermal_gate": run.get("thermal_gate"),
        "frontend": run.get("frontend"),
    }


def aggregate(summaries: list) -> dict:
    valid = [s for s in summaries if s["valid"]]
    walls = [s["wall_seconds"] for s in valid if s["wall_seconds"] is not None]
    pps = [s["pictures_per_sec"] for s in valid if s["pictures_per_sec"] is not None]
    longests = [s["frames"]["longest_ns"] for s in valid if s["frames"]["longest_ns"] is not None]
    p95s = [s["frames"]["p95_ns"] for s in valid if s["frames"].get("p95_ns") is not None]
    p99s = [s["frames"]["p99_ns"] for s in valid if s["frames"].get("p99_ns") is not None]
    medians = [s["frames"]["median_ns"] for s in valid if s["frames"].get("median_ns") is not None]
    return {
        "repetitions": len(summaries),
        "valid_repetitions": len(valid),
        "invalid_repetitions": len(summaries) - len(valid),
        "wall_seconds_median": statistics.median(walls) if walls else None,
        "wall_seconds": walls,
        "pictures_per_sec_median": statistics.median(pps) if pps else None,
        "longest_frame_ns_median": statistics.median(longests) if longests else None,
        "frame_median_ns": statistics.median(medians) if medians else None,
        "frame_p95_ns_median": statistics.median(p95s) if p95s else None,
        "frame_p99_ns_median": statistics.median(p99s) if p99s else None,
        "all_valid": len(valid) == len(summaries) and len(summaries) > 0,
    }


def bottleneck_map(bench: dict | None) -> dict:
    if not bench:
        return {"ok": False, "reason": "no instrumentation JSON"}
    samples = bench.get("samples") or []
    if not samples:
        return {"ok": False, "reason": "no samples"}

    def total(key):
        return sum(float(s.get(key) or 0) for s in samples)

    wall = total("frame_ns") or 1.0
    shares = {
        "cpu_thread": total("cpu_ns") / wall,
        "gpu_thread": total("gpu_ns") / wall,
        "audio_thread": total("audio_ns") / wall,
        "main_thread": total("main_ns") / wall,
        "jit_execute": total("jit_execute_ns") / wall,
        "jit_translate": total("jit_translate_ns") / wall,
        "gx_submit_cpu": total("gx_submit_ns") / wall,
        "gpu_proxy": total("gpu_proxy_ns") / wall,
        "gpu_timer": total("gpu_timer_ns") / wall,
        "fifo_producer_wait": total("fifo_producer_wait_ns") / wall,
        "fifo_consumer_wait": total("fifo_consumer_wait_ns") / wall,
        "audio_mix": total("audio_mix_ns") / wall,
    }
    translate = total("jit_translate_ns")
    execute = total("jit_execute_ns")
    split = None
    if translate + execute > 0:
        split = {
            "translate_ns": translate,
            "execute_ns": execute,
            "translate_share": translate / (translate + execute),
            "execute_share": execute / (translate + execute),
        }
    deep = bench.get("deep") or {}
    fifo = deep.get("fifo_events") or {}
    producer = [float(s.get("fifo_producer_wait_ns") or 0) for s in samples]
    consumer = [float(s.get("fifo_consumer_wait_ns") or 0) for s in samples]
    return {
        "ok": True,
        "mode": bench.get("mode", "light"),
        "gpu_time_kind": bench.get("gpu_time_kind"),
        "gpu_note": "gpu_timer is hardware time when queries work; gpu_proxy is GPU-thread CPU time",
        "time_share": shares,
        "translate_vs_execute": split,
        "hottest_blocks": deep.get("hottest_blocks") or [],
        "jit_cache": {
            "hits": deep.get("jit_cache_hits"),
            "misses": deep.get("jit_cache_misses"),
            "invalidations": deep.get("jit_invalidations"),
            "flushes": deep.get("jit_flushes"),
        },
        "fifo": {
            "producer_wait_ns_median": statistics.median(producer) if producer else None,
            "consumer_wait_ns_median": statistics.median(consumer) if consumer else None,
            "stalls": fifo.get("stalls"),
            "events_used": fifo.get("used"),
            "events_overflow": fifo.get("overflow"),
        },
        "helpers": deep.get("helpers"),
        "gfx_stages": deep.get("gfx_stages"),
        "threads": deep.get("threads"),
        "memory": deep.get("memory"),
        "overhead": deep.get("overhead"),
        "late_fields": bench.get("late_fields"),
    }


def gaming_readiness(summary: dict) -> str:
    if not summary.get("valid"):
        return "fault"
    underruns = summary.get("audio_underruns") or 0
    if underruns:
        return "audio sync problem"
    frames = summary.get("frames") or {}
    p99 = frames.get("p99_ms")
    longest = frames.get("longest_ms")
    if (p99 is not None and p99 > STUTTER_P99_MS) or (
        longest is not None and longest > STUTTER_LONGEST_MS
    ):
        pps = summary.get("pictures_per_sec")
        if pps is not None and pps >= FULL_SPEED_PICS:
            return "stutter problem"
    pps = summary.get("pictures_per_sec")
    wall = summary.get("wall_seconds")
    full = False
    if pps is not None and pps >= FULL_SPEED_PICS:
        full = True
    if wall is not None and wall <= FULL_SPEED_SECONDS * 1.05:
        full = True
    if full and not (
        (p99 is not None and p99 > STUTTER_P99_MS)
        or (longest is not None and longest > STUTTER_LONGEST_MS)
    ):
        return "full-speed candidate"
    if (p99 is not None and p99 > STUTTER_P99_MS) or (
        longest is not None and longest > STUTTER_LONGEST_MS
    ):
        return "stutter problem"
    return "below full speed"


def score_categories(payload: dict) -> dict:
    runs = payload.get("runs") or []
    agg = payload.get("aggregate") or {}
    valid = bool(agg.get("all_valid"))
    pps = agg.get("pictures_per_sec_median")
    longest = agg.get("longest_frame_ns_median")
    first = runs[0] if runs else {}
    readiness = gaming_readiness(first) if first else "unavailable"
    return {
        "Runs": {
            "fed_by": "core starts and PurMark reaches a checksummed result",
            "value": "valid" if valid else "invalid or incomplete",
        },
        "Faults": {
            "fed_by": "checksum mismatch, nonzero return, missing result",
            "value": agg.get("invalid_repetitions"),
        },
        "Speed": {
            "fed_by": "wall-clock vs 42 s and pictures a second",
            "pictures_per_sec_median": pps,
            "wall_seconds_median": agg.get("wall_seconds_median"),
        },
        "Stutter": {
            "fed_by": "median / p95 / p99 / longest frame and late fields",
            "p95_ns_median": agg.get("frame_p95_ns_median"),
            "p99_ns_median": agg.get("frame_p99_ns_median"),
            "longest_ns_median": longest,
        },
        "Battery": {
            "fed_by": "sysfs clock, temperature, power; missing stays unavailable",
            "sysfs": (payload.get("meta") or {}).get("sysfs"),
        },
        "Accuracy": {
            "fed_by": "SAME RUN CHECK DF72F8B4; DOL internal score is ignored",
            "checksum_ok": valid,
        },
        "gaming_readiness": readiness,
        "points_assigned": False,
        "note": "Categories stay Runs 10, Faults 15, Speed 25, Stutter 15, Battery 15, Accuracy 20. This report does not assign points.",
    }


def render_report(payload: dict) -> str:
    cats = score_categories(payload)
    lines = [
        "# PNGC benchmark report",
        "",
        f"Mode: {payload.get('mode')}",
        f"Gaming readiness: {cats['gaming_readiness']}",
        "",
        "Score categories (no points assigned):",
    ]
    for name in ("Runs", "Faults", "Speed", "Stutter", "Battery", "Accuracy"):
        lines.append(f"- {name}: {json.dumps(cats[name], sort_keys=True)}")
    lines.append("")
    lines.append(cats["note"])
    if payload.get("diagnostic_map"):
        dm = payload["diagnostic_map"]
        lines.append("")
        lines.append("## Bottleneck map")
        lines.append(f"Instrumentation mode: {dm.get('mode')}")
        if dm.get("translate_vs_execute"):
            sp = dm["translate_vs_execute"]
            lines.append(
                f"Translate vs execute: translate {sp['translate_share']:.3f}, execute {sp['execute_share']:.3f}"
            )
        if dm.get("hottest_blocks"):
            lines.append("Hottest JIT blocks:")
            for b in dm["hottest_blocks"][:8]:
                lines.append(
                    f"- {b.get('addr')} execs={b.get('execs')} sampled_ns={b.get('sampled_ns')}"
                )
        fifo = dm.get("fifo") or {}
        lines.append(
            f"FIFO stalls: {fifo.get('stalls')} producer_wait_median_ns={fifo.get('producer_wait_ns_median')}"
        )
        gfx = dm.get("gfx_stages") or {}
        if gfx:
            lines.append("Graphics stages (CPU timers, no renderer change):")
            for name in (
                "vertex_load",
                "gx_decode",
                "texture_decode",
                "efb_copy",
                "xfb_copy",
                "submit",
            ):
                stage = gfx.get(name) or {}
                lines.append(f"- {name}: count={stage.get('count')} ns={stage.get('ns')}")
    if payload.get("opt_matrix"):
        lines.append("")
        lines.append("## Opt matrix")
        for row in payload["opt_matrix"]:
            lines.append(
                f"- {row.get('label')}: valid={row.get('aggregate', {}).get('all_valid')} "
                f"wall_median={row.get('aggregate', {}).get('wall_seconds_median')}"
            )
    if payload.get("compare"):
        lines.append("")
        lines.append("## Compare")
        for row in payload["compare"]:
            flag = "SIGNIFICANT" if row.get("noise", {}).get("significant") else "noise"
            valid = row.get("aggregate", {}).get("all_valid")
            lines.append(
                f"- {row.get('option')}={row.get('value')}: valid={valid} {flag} "
                f"wall_median={row.get('aggregate', {}).get('wall_seconds_median')}"
            )
    if payload.get("combo"):
        lines.append("")
        lines.append("## Combo")
        for row in payload["combo"]:
            lines.append(
                f"- {row.get('label')}: valid={row.get('aggregate', {}).get('all_valid')} "
                f"wall_median={row.get('aggregate', {}).get('wall_seconds_median')}"
            )
    lines.append("")
    lines.append("No handheld measurement is claimed unless the run was done on the device.")
    return "\n".join(lines) + "\n"


def write_outputs(out_dir: Path, payload: dict):
    out_dir.mkdir(parents=True, exist_ok=True)
    json_path = out_dir / "pngc-benchmark.json"
    txt_path = out_dir / "pngc-benchmark.txt"
    json_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    lines = []
    lines.append("PNGC benchmark")
    lines.append(f"mode: {payload['mode']}")
    lines.append(f"valid: {payload['aggregate']['all_valid']}")
    lines.append(f"checksum expected: {EXPECTED_CHECKSUM}")
    agg = payload["aggregate"]
    lines.append(f"valid repetitions: {agg['valid_repetitions']} / {agg['repetitions']}")
    if agg["wall_seconds_median"] is not None:
        lines.append(f"wall median: {agg['wall_seconds_median']:.3f} s")
    if agg["pictures_per_sec_median"] is not None:
        lines.append(f"pictures/s median: {agg['pictures_per_sec_median']:.2f}")
    for i, s in enumerate(payload["runs"], 1):
        fr = s["frames"]
        lines.append(
            f"run {i}: valid={s['valid']} checksum={s['checksum']['got']} "
            f"wall={s['wall_seconds']} "
            f"median_ms={fr['median_ms'] if fr['median_ms'] is not None else 'unavailable'} "
            f"p95_ms={fr['p95_ms'] if fr['p95_ms'] is not None else 'unavailable'} "
            f"p99_ms={fr['p99_ms'] if fr['p99_ms'] is not None else 'unavailable'} "
            f"longest_ms={fr['longest_ms'] if fr['longest_ms'] is not None else 'unavailable'}"
        )
    if payload.get("compare"):
        lines.append("option comparison (one option at a time vs baseline):")
        for row in payload["compare"]:
            noise = row.get("noise") or {}
            lines.append(
                f"  {row['option']}={row['value']}: valid={row['aggregate']['all_valid']} "
                f"wall_median={row['aggregate']['wall_seconds_median']} "
                f"significant={noise.get('significant')} p={noise.get('mann_whitney_p')}"
            )
    if payload.get("combo"):
        lines.append("combinations:")
        for row in payload["combo"]:
            lines.append(
                f"  {row['label']}: valid={row['aggregate']['all_valid']} "
                f"wall_median={row['aggregate']['wall_seconds_median']}"
            )
    if payload.get("diagnostic_text"):
        lines.append(payload["diagnostic_text"])
    txt_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    report_path = out_dir / "pngc-report.md"
    report_path.write_text(render_report(payload), encoding="utf-8")
    return json_path, txt_path


def collect_meta(args, dol_info: dict) -> dict:
    core = Path(args.core) if args.core else None
    repo = Path(args.repo) if args.repo else Path(__file__).resolve().parents[3]
    return {
        "core_pack_commit": git_id(repo),
        "core_sha256": file_sha256_or_unavailable(core),
        "core_path": str(core) if core else "unavailable",
        "build_flags": args.build_flags or "unavailable",
        "renderer": args.renderer or "OGL",
        "internal_resolution": args.efb_scale or "unavailable",
        "display_resolution": args.display or "unavailable",
        "sysfs": read_sysfs(),
        "dol": dol_info,
        "instrumentation": bool(args.instrumentation),
        "deep": bool(getattr(args, "deep", False)),
        "warmup": args.warmup,
        "repetitions": args.reps,
        "window_seconds": getattr(args, "window_seconds", 0),
        "shipped_option_defaults": {
            "dolphin_reorder_code": "disabled",
            "dolphin_thread_places": "disabled",
            "dolphin_known_copy_hash": "disabled",
            "dolphin_fast_routines": "disabled",
            "dolphin_translate_loops": "disabled",
            "dolphin_fast_float_moves": "enabled",
            "dolphin_fifo_batches": "enabled",
            "dolphin_run_ahead": "disabled",
            "dolphin_skip_draw_wait": "disabled",
        },
        "note": "No handheld measurement is claimed by this runner output unless the run was actually done on the device.",
    }


def run_series(args, dol: Path, extra_opts: dict, mock: bool, deep=False) -> tuple[list, list]:
    summaries = []
    raw = []
    total = args.warmup + args.reps
    for i in range(total):
        if mock:
            result = mock_run(i, extra_opts)
            if deep:
                result["bench"] = mock_deep_bench(i, extra_opts)
            result["returncode"] = 0
        else:
            bench_out = Path(args.out) / f"bench-{i}.json"
            result = run_retroarch(args, dol, bench_out, extra_opts)
        raw.append(result)
        if i < args.warmup:
            continue
        summaries.append(one_summary(result))
    return summaries, raw


def cmd_standard(args, mock=False):
    dol = Path(args.dol)
    dol_info = inspect_dol(dol) if dol.is_file() else {
        "path": str(dol),
        "sha256": "unavailable",
        "version_text": "unavailable",
    }
    if dol.is_file() and dol_info.get("version_text") not in (EXPECTED_DOL_VERSION_TEXT, "unavailable"):
        print(f"warning: DOL version text is {dol_info.get('version_text')}, expected {EXPECTED_DOL_VERSION_TEXT}", file=sys.stderr)
    summaries, raw = run_series(args, dol, {}, mock)
    payload = {
        "mode": "standard",
        "meta": collect_meta(args, dol_info),
        "runs": summaries,
        "aggregate": aggregate(summaries),
        "raw_checksums": [r.get("checksum") for r in raw[args.warmup :]],
    }
    paths = write_outputs(Path(args.out), payload)
    print(paths[1].read_text(encoding="utf-8"))
    return 0 if payload["aggregate"]["all_valid"] else 2


def compare_row(opt, value, summaries, base_agg):
    agg = aggregate(summaries)
    noise = None
    if agg["all_valid"] and base_agg.get("all_valid"):
        noise = noise_check(
            base_agg.get("wall_seconds") or [],
            agg.get("wall_seconds") or [],
            base_agg.get("frame_p99_ns_median"),
            agg.get("frame_p99_ns_median"),
        )
        noise["median_delta_s"] = None
        if agg["wall_seconds_median"] is not None and base_agg.get("wall_seconds_median") is not None:
            noise["median_delta_s"] = agg["wall_seconds_median"] - base_agg["wall_seconds_median"]
        noise["p95_delta_ns"] = None
        if agg.get("frame_p95_ns_median") is not None and base_agg.get("frame_p95_ns_median") is not None:
            noise["p95_delta_ns"] = agg["frame_p95_ns_median"] - base_agg["frame_p95_ns_median"]
        noise["p99_delta_ns"] = None
        if agg.get("frame_p99_ns_median") is not None and base_agg.get("frame_p99_ns_median") is not None:
            noise["p99_delta_ns"] = agg["frame_p99_ns_median"] - base_agg["frame_p99_ns_median"]
    return {
        "option": opt,
        "value": value,
        "runs": summaries,
        "aggregate": agg,
        "noise": noise,
        "invalid_because_checksum": not agg["all_valid"],
    }


def cmd_compare(args, mock=False):
    dol = Path(args.dol)
    dol_info = inspect_dol(dol) if dol.is_file() else {"path": str(dol)}
    base_summaries, _ = run_series(args, dol, {}, mock)
    base_agg = aggregate(base_summaries)
    options = [args.option] if args.option else COMPARE_OPTIONS
    compare = []
    for opt in options:
        spec = AUDIT_OPTIONS.get(opt, {"default": "disabled", "toggle": "enabled"})
        value = spec["toggle"]
        summaries, _ = run_series(args, dol, {opt: value}, mock)
        compare.append(compare_row(opt, value, summaries, base_agg))
    payload = {
        "mode": "optimization-comparison",
        "meta": collect_meta(args, dol_info),
        "runs": base_summaries,
        "aggregate": base_agg,
        "compare": compare,
        "options_covered": options,
    }
    paths = write_outputs(Path(args.out), payload)
    print(paths[1].read_text(encoding="utf-8"))
    ok = payload["aggregate"]["all_valid"] and all(c["aggregate"]["all_valid"] for c in compare)
    return 0 if ok else 2


def combo_configs():
    """Pairwise combos of the focus trio, plus the full trio and the three handheld options."""
    configs = []
    focus = COMBO_FOCUS
    # each focus option alone is already in compare; combo tests pairs and the trio
    for i, a in enumerate(focus):
        for b in focus[i + 1 :]:
            opts = {}
            for name in (a, b):
                opts[name] = AUDIT_OPTIONS[name]["toggle"]
            configs.append(("+".join(f"{k}={v}" for k, v in opts.items()), opts))
    trio = {name: AUDIT_OPTIONS[name]["toggle"] for name in focus}
    configs.append(("+".join(f"{k}={v}" for k, v in trio.items()), trio))
    handheld = {
        "dolphin_run_ahead": "enabled",
        "dolphin_reorder_code": "enabled",
        "dolphin_known_copy_hash": "enabled",
    }
    configs.append(("handheld-three", handheld))
    return configs


def cmd_opt_matrix(args, mock=False):
    dol = Path(args.dol)
    dol_info = inspect_dol(dol) if dol.is_file() else {"path": str(dol)}
    rows = []
    base_agg = None
    for label, opts in OPT_MATRIX:
        summaries, _ = run_series(args, dol, opts, mock)
        agg = aggregate(summaries)
        if label == "baseline":
            base_agg = agg
        row = {
            "label": label,
            "options": opts,
            "runs": summaries,
            "aggregate": agg,
        }
        if base_agg and label != "baseline":
            row["noise"] = compare_row(label, "on", summaries, base_agg).get("noise")
        rows.append(row)
    payload = {
        "mode": "opt-matrix",
        "meta": collect_meta(args, dol_info),
        "runs": rows[0]["runs"] if rows else [],
        "aggregate": rows[0]["aggregate"] if rows else aggregate([]),
        "opt_matrix": rows,
        "priority": [label for label, _ in OPT_MATRIX],
    }
    paths = write_outputs(Path(args.out), payload)
    print(paths[1].read_text(encoding="utf-8"))
    ok = all(r["aggregate"]["all_valid"] for r in rows)
    return 0 if ok else 2


def cmd_combo(args, mock=False):
    dol = Path(args.dol)
    dol_info = inspect_dol(dol) if dol.is_file() else {"path": str(dol)}
    base_summaries, _ = run_series(args, dol, {}, mock)
    rows = []
    for label, opts in combo_configs():
        summaries, _ = run_series(args, dol, opts, mock)
        rows.append(
            {
                "label": label,
                "options": opts,
                "runs": summaries,
                "aggregate": aggregate(summaries),
            }
        )
    payload = {
        "mode": "combo",
        "meta": collect_meta(args, dol_info),
        "runs": base_summaries,
        "aggregate": aggregate(base_summaries),
        "combo": rows,
    }
    paths = write_outputs(Path(args.out), payload)
    print(paths[1].read_text(encoding="utf-8"))
    ok = payload["aggregate"]["all_valid"] and all(r["aggregate"]["all_valid"] for r in rows)
    return 0 if ok else 2


def format_diagnostic(dm: dict) -> str:
    if not dm.get("ok"):
        return f"diagnostic failed: {dm.get('reason')}"
    lines = ["bottleneck map"]
    lines.append(f"mode: {dm.get('mode')}")
    lines.append(f"gpu_time_kind: {dm.get('gpu_time_kind')} ({dm.get('gpu_note')})")
    shares = dm.get("time_share") or {}
    for key in sorted(shares, key=lambda k: shares[k], reverse=True):
        lines.append(f"  share {key}: {shares[key]:.3f}")
    split = dm.get("translate_vs_execute")
    if split:
        lines.append(
            f"translate {split['translate_ns']:.0f} ns vs execute {split['execute_ns']:.0f} ns"
        )
    for b in dm.get("hottest_blocks") or []:
        lines.append(
            f"hot block {b.get('addr')} execs={b.get('execs')} sampled_ns={b.get('sampled_ns')} "
            f"translate_ns={b.get('translate_ns')}"
        )
    fifo = dm.get("fifo") or {}
    lines.append(
        f"FIFO stalls={fifo.get('stalls')} producer_median_ns={fifo.get('producer_wait_ns_median')} "
        f"consumer_median_ns={fifo.get('consumer_wait_ns_median')}"
    )
    if dm.get("overhead"):
        oh = dm["overhead"]
        lines.append(
            f"overhead increments={oh.get('counter_increments')} per_field={oh.get('increments_per_field')}"
        )
    return "\n".join(lines)


def cmd_diagnostic(args, mock=False):
    dol = Path(args.dol) if args.dol else Path("unavailable")
    dol_info = inspect_dol(dol) if dol.is_file() else {"path": str(dol)}
    bench = None
    summaries = []
    if args.bench_json:
        bench = load_bench_json(Path(args.bench_json))
        summaries = [
            one_summary(
                {
                    "checksum": args.checksum or EXPECTED_CHECKSUM,
                    "wall_seconds": None,
                    "returncode": 0,
                    "bench": bench,
                    "pictures_per_sec": None,
                }
            )
        ]
    elif mock or args.mock_dol:
        args.deep = True
        summaries, raw = run_series(args, dol, {}, True, deep=True)
        bench = raw[-1]["bench"]
    else:
        args.deep = True
        args.instrumentation = True
        summaries, raw = run_series(args, dol, {}, False, deep=True)
        bench = raw[-1].get("bench") if raw else None
    dm = bottleneck_map(bench)
    payload = {
        "mode": "diagnostic",
        "meta": collect_meta(args, dol_info),
        "runs": summaries,
        "aggregate": aggregate(summaries) if summaries else aggregate([]),
        "diagnostic_map": dm,
        "diagnostic_text": format_diagnostic(dm),
    }
    paths = write_outputs(Path(args.out), payload)
    print(paths[1].read_text(encoding="utf-8"))
    return 0 if dm.get("ok") else 2


def backend_metrics(summaries, raw, warmup):
    """Pull the fields a GLES vs Vulkan compare must keep. Missing stays unavailable."""
    agg = aggregate(summaries)
    shares = []
    kinds = []
    for run in raw[warmup:]:
        mapped = bottleneck_map(run.get("bench"))
        if mapped.get("ok"):
            shares.append(mapped.get("time_share") or {})
            kinds.append(mapped.get("gpu_time_kind") or "unavailable")

    def median_share(key):
        vals = [row.get(key) for row in shares if row.get(key) is not None]
        return statistics.median(vals) if vals else "unavailable"

    return {
        "all_valid": agg.get("all_valid"),
        "wall_seconds_median": agg.get("wall_seconds_median"),
        "frame_median_ns": agg.get("frame_median_ns"),
        "frame_p95_ns_median": agg.get("frame_p95_ns_median"),
        "frame_p99_ns_median": agg.get("frame_p99_ns_median"),
        "cpu_thread_share": median_share("cpu_thread"),
        "gx_submit_cpu_share": median_share("gx_submit_cpu"),
        "gpu_timer_share": median_share("gpu_timer"),
        "gpu_proxy_share": median_share("gpu_proxy"),
        "gpu_time_kind": kinds[0] if kinds else "unavailable",
        "checksum_required": EXPECTED_CHECKSUM,
    }


def cmd_vulkan(args, mock=False):
    """Compare the GLES core with the Vulkan core. Same checksum rules. No speed claim."""
    dol = Path(args.dol)
    dol_info = inspect_dol(dol) if dol.is_file() else {"path": str(dol)}
    gles_core = args.core
    vk_core = args.vulkan_core
    args.core = gles_core
    gles_summaries, gles_raw = run_series(args, dol, {"dolphin_gfx_backend": "gles"}, mock)
    if not mock and not vk_core:
        print("vulkan mode needs --vulkan-core for a live run", file=sys.stderr)
        return 2
    args.core = vk_core or gles_core
    vk_summaries, vk_raw = run_series(args, dol, {"dolphin_gfx_backend": "vulkan"}, mock)
    args.core = gles_core
    gles = backend_metrics(gles_summaries, gles_raw, args.warmup)
    vulkan = backend_metrics(vk_summaries, vk_raw, args.warmup)
    # one_summary may not carry sysfs; attach the host snapshot once.
    host = read_sysfs()
    payload = {
        "mode": "vulkan-compare",
        "meta": collect_meta(args, dol_info),
        "gles": {"runs": gles_summaries, "metrics": gles},
        "vulkan": {"runs": vk_summaries, "metrics": vulkan},
        "host_sysfs": host,
        "note": "Same SAME RUN CHECK on both backends. A faster Vulkan number is not claimed here.",
    }
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "pngc-benchmark.json").write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    lines = [
        "PNGC GLES vs Vulkan",
        f"GLES valid={gles['all_valid']} wall_median={gles['wall_seconds_median']} frame_median_ns={gles['frame_median_ns']}",
        f"Vulkan valid={vulkan['all_valid']} wall_median={vulkan['wall_seconds_median']} frame_median_ns={vulkan['frame_median_ns']}",
        f"GLES cpu={gles['cpu_thread_share']} gx_submit={gles['gx_submit_cpu_share']} gpu_timer={gles['gpu_timer_share']}",
        f"Vulkan cpu={vulkan['cpu_thread_share']} gx_submit={vulkan['gx_submit_cpu_share']} gpu_timer={vulkan['gpu_timer_share']}",
        f"temperatures={host.get('temperatures')}",
        "No handheld measurement is claimed unless the run was done on the device.",
    ]
    text = "\n".join(lines) + "\n"
    (out / "pngc-benchmark.txt").write_text(text, encoding="utf-8")
    print(text)
    ok = bool(gles["all_valid"] and vulkan["all_valid"])
    return 0 if ok else 2


def cmd_report(args):
    src = Path(args.input or (Path(args.out) / "pngc-benchmark.json"))
    if not src.is_file():
        print(f"missing results JSON: {src}", file=sys.stderr)
        return 2
    payload = json.loads(src.read_text(encoding="utf-8"))
    text = render_report(payload)
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    report_path = out / "pngc-report.md"
    report_path.write_text(text, encoding="utf-8")
    print(text)
    return 0


def build_parser():
    p = argparse.ArgumentParser(description="PNGC PurMark benchmark runner")
    p.add_argument(
        "mode",
        choices=["standard", "compare", "combo", "opt-matrix", "diagnostic", "report", "mock", "vulkan"],
    )
    p.add_argument("--dol", default="", help="Path to GameCube Benchmark.dol")
    p.add_argument("--core", default="", help="Path to dolphin_libretro.so")
    p.add_argument("--retroarch", default="retroarch")
    p.add_argument("--retroarch-config", default="")
    p.add_argument("--frontend", default="retroarch", choices=["retroarch", "minarch", "host"])
    p.add_argument("--minarch", default="minarch.elf")
    p.add_argument("--host", default="pngc_host")
    p.add_argument("--window-seconds", type=int, default=0)
    p.add_argument("--out", default="pngc-bench-out")
    p.add_argument("--repo", default="")
    p.add_argument("--checksum", default="", help="SAME RUN CHECK read from the result page")
    p.add_argument("--warmup", type=int, default=1)
    p.add_argument("--reps", type=int, default=5)
    p.add_argument("--instrumentation", action="store_true", default=True)
    p.add_argument("--no-instrumentation", action="store_false", dest="instrumentation")
    p.add_argument("--option", default="", help="compare mode: one core option")
    p.add_argument("--build-flags", default="")
    p.add_argument("--renderer", default="OGL")
    p.add_argument("--efb-scale", default="")
    p.add_argument("--display", default="")
    p.add_argument("--mock-dol", action="store_true", help="mock mode: skip DOL file checks")
    p.add_argument("--bench-json", default="", help="diagnostic mode: ingest a deep pngc-bench.json")
    p.add_argument("--input", default="", help="report mode: results JSON")
    p.add_argument("--deep", action="store_true", help="set PNGC_BENCH=deep for a live run")
    p.add_argument("--vulkan-core", default="", help="vulkan mode: dolphin_vulkan_libretro.so")
    return p


def ensure_mock_dol(args):
    if args.dol and Path(args.dol).is_file():
        return
    standin = Path(args.out)
    standin.mkdir(parents=True, exist_ok=True)
    fake = standin / "mock.dol"
    fake.write_bytes(b"PurMark Emulation Benchmarks: GAMECUBE, VERSION 2\nSAME RUN CHECK\n")
    args.dol = str(fake)


def main(argv=None):
    args = build_parser().parse_args(argv)
    if args.mode != "report" and args.reps < 5:
        print("need at least 5 repetitions", file=sys.stderr)
        return 2
    if args.mode == "mock":
        ensure_mock_dol(args)
        return cmd_standard(args, mock=True)
    if args.mode == "vulkan" and (args.mock_dol or not args.core):
        ensure_mock_dol(args)
        return cmd_vulkan(args, mock=True)
    if args.mode == "report":
        return cmd_report(args)
    if args.mode == "diagnostic":
        if args.mock_dol or not args.core:
            ensure_mock_dol(args)
            return cmd_diagnostic(args, mock=True)
        if not args.dol or not Path(args.dol).is_file():
            if args.bench_json:
                return cmd_diagnostic(args, mock=False)
            print("DOL path required", file=sys.stderr)
            return 2
        return cmd_diagnostic(args, mock=False)
    if args.mode in ("compare", "combo", "opt-matrix") and (args.mock_dol or not args.core):
        ensure_mock_dol(args)
        if args.mode == "compare":
            return cmd_compare(args, mock=True)
        if args.mode == "opt-matrix":
            return cmd_opt_matrix(args, mock=True)
        return cmd_combo(args, mock=True)
    if not args.dol or not Path(args.dol).is_file():
        print("DOL path required", file=sys.stderr)
        return 2
    if args.mode == "standard":
        if not args.core:
            print("core path required for a live run; use mode mock to test the runner", file=sys.stderr)
            return 2
        return cmd_standard(args, mock=False)
    if args.mode == "compare":
        if not args.core:
            print("core path required for a live run", file=sys.stderr)
            return 2
        return cmd_compare(args, mock=False)
    if args.mode == "combo":
        if not args.core:
            print("core path required for a live run", file=sys.stderr)
            return 2
        return cmd_combo(args, mock=False)
    if args.mode == "opt-matrix":
        if not args.core:
            print("core path required for a live run", file=sys.stderr)
            return 2
        return cmd_opt_matrix(args, mock=False)
    if args.mode == "vulkan":
        if not args.core or not args.vulkan_core:
            print("vulkan mode needs --core and --vulkan-core for a live run", file=sys.stderr)
            return 2
        return cmd_vulkan(args, mock=False)
    return 2


if __name__ == "__main__":
    sys.exit(main())
