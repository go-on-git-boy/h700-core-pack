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

COMPARE_OPTIONS = [
    "dolphin_run_ahead",
    "dolphin_reorder_code",
    "dolphin_known_copy_hash",
    "dolphin_fast_float_moves",
    "dolphin_translate_loops",
    "dolphin_fast_routines",
    "dolphin_skip_draw_wait",
    "dolphin_auto_cpu_clock",
    "dolphin_fifo_batches",
]


def unavailable(value):
    return "unavailable" if value is None else value


def read_text(path: Path):
    try:
        return path.read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        return None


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


def mock_run(rep: int, option_overrides: dict | None = None) -> dict:
    """Deterministic fake instrumentation for runner tests. Not a device result."""
    frames = []
    base = 23_800_000 + (rep % 3) * 50_000
    if option_overrides and option_overrides.get("dolphin_run_ahead") == "enabled":
        base -= 400_000
    for i in range(120):
        frames.append(base + (i % 7) * 80_000)
    samples = []
    t = 0
    for i, fr in enumerate(frames):
        t += fr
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
                "gx_draws": 350,
                "gx_tex_uploads": 2,
                "gx_submit_ns": int(fr * 0.18),
                "gpu_timer_ns": 0,
                "gpu_proxy_ns": int(fr * 0.38),
                "gpu_time_kind": "proxy_gpu_thread_cpu",
                "audio_mix_ns": int(fr * 0.03),
                "audio_underruns": 0,
                "late": 1 if fr > 25_000_000 else 0,
            }
        )
    wall_s = t / 1e9
    return {
        "checksum": EXPECTED_CHECKSUM,
        "wall_seconds": wall_s,
        "pictures_per_sec": len(frames) / wall_s,
        "bench": {
            "format": "pngc-bench-v1",
            "instrumentation": True,
            "gpu_time_kind": "proxy_gpu_thread_cpu",
            "fields": len(frames),
            "late_fields": sum(s["late"] for s in samples),
            "samples": samples,
            "mock": True,
        },
        "options": option_overrides or {},
    }


def run_retroarch(args, dol: Path, bench_out: Path, extra_opts: dict) -> dict:
    env = os.environ.copy()
    env["PNGC_BENCH"] = "1" if args.instrumentation else "0"
    env["PNGC_BENCH_OUT"] = str(bench_out)
    cmd = [
        args.retroarch,
        "-L",
        str(args.core),
        str(dol),
    ]
    if args.retroarch_config:
        cmd.extend(["-c", args.retroarch_config])
    t0 = time.monotonic()
    proc = subprocess.run(cmd, env=env, capture_output=True, text=True)
    wall = time.monotonic() - t0
    log = (proc.stdout or "") + "\n" + (proc.stderr or "")
    checksum = args.checksum
    if not checksum and EXPECTED_CHECKSUM in log.upper():
        checksum = EXPECTED_CHECKSUM
    bench = load_bench_json(bench_out)
    frames = frames_from_bench(bench)
    pics = None
    if frames:
        pics = len(frames) / wall if wall > 0 else None
    return {
        "returncode": proc.returncode,
        "checksum": checksum,
        "wall_seconds": wall,
        "pictures_per_sec": pics,
        "bench": bench,
        "log_tail": log[-4000:],
        "options": extra_opts,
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
    }


def aggregate(summaries: list) -> dict:
    valid = [s for s in summaries if s["valid"]]
    walls = [s["wall_seconds"] for s in valid if s["wall_seconds"] is not None]
    pps = [s["pictures_per_sec"] for s in valid if s["pictures_per_sec"] is not None]
    longests = [s["frames"]["longest_ns"] for s in valid if s["frames"]["longest_ns"] is not None]
    return {
        "repetitions": len(summaries),
        "valid_repetitions": len(valid),
        "invalid_repetitions": len(summaries) - len(valid),
        "wall_seconds_median": statistics.median(walls) if walls else None,
        "pictures_per_sec_median": statistics.median(pps) if pps else None,
        "longest_frame_ns_median": statistics.median(longests) if longests else None,
        "all_valid": len(valid) == len(summaries) and len(summaries) > 0,
    }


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
            lines.append(
                f"  {row['option']}={row['value']}: valid={row['aggregate']['all_valid']} "
                f"wall_median={row['aggregate']['wall_seconds_median']}"
            )
    if payload.get("diagnostic"):
        lines.append(payload["diagnostic"])
    txt_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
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
        "warmup": args.warmup,
        "repetitions": args.reps,
        "note": "No handheld measurement is claimed by this runner output unless the run was actually done on the device.",
    }


def run_series(args, dol: Path, extra_opts: dict, mock: bool) -> tuple[list, list]:
    summaries = []
    raw = []
    total = args.warmup + args.reps
    for i in range(total):
        if mock:
            result = mock_run(i, extra_opts)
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


def cmd_compare(args, mock=False):
    dol = Path(args.dol)
    dol_info = inspect_dol(dol) if dol.is_file() else {"path": str(dol)}
    base_summaries, _ = run_series(args, dol, {}, mock)
    options = [args.option] if args.option else COMPARE_OPTIONS
    compare = []
    for opt in options:
        # Toggle away from the documented default.
        default_on = opt in ("dolphin_fast_float_moves", "dolphin_fifo_batches")
        value = "disabled" if default_on else "enabled"
        summaries, _ = run_series(args, dol, {opt: value}, mock)
        compare.append(
            {
                "option": opt,
                "value": value,
                "runs": summaries,
                "aggregate": aggregate(summaries),
            }
        )
    payload = {
        "mode": "optimization-comparison",
        "meta": collect_meta(args, dol_info),
        "runs": base_summaries,
        "aggregate": aggregate(base_summaries),
        "compare": compare,
    }
    paths = write_outputs(Path(args.out), payload)
    print(paths[1].read_text(encoding="utf-8"))
    ok = payload["aggregate"]["all_valid"] and all(c["aggregate"]["all_valid"] for c in compare)
    return 0 if ok else 2


def cmd_diagnostic(args):
    payload = {
        "mode": "diagnostic",
        "meta": collect_meta(args, inspect_dol(Path(args.dol)) if Path(args.dol).is_file() else {}),
        "runs": [],
        "aggregate": aggregate([]),
        "diagnostic": (
            "TODO: deep diagnostic mode is not implemented. "
            "Use standard mode with --instrumentation for per-frame counters, "
            "or comparison mode to toggle one core option at a time."
        ),
    }
    paths = write_outputs(Path(args.out), payload)
    print(paths[1].read_text(encoding="utf-8"))
    return 0


def build_parser():
    p = argparse.ArgumentParser(description="PNGC PurMark benchmark runner")
    p.add_argument("mode", choices=["standard", "compare", "diagnostic", "mock"])
    p.add_argument("--dol", default="", help="Path to GameCube Benchmark.dol")
    p.add_argument("--core", default="", help="Path to dolphin_libretro.so")
    p.add_argument("--retroarch", default="retroarch")
    p.add_argument("--retroarch-config", default="")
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
    return p


def main(argv=None):
    args = build_parser().parse_args(argv)
    if args.reps < 5:
        print("need at least 5 repetitions", file=sys.stderr)
        return 2
    if args.mode == "mock":
        if not args.dol:
            # Write a tiny stand-in so inspect_dol has a file; mock runs do not execute it.
            standin = Path(args.out)
            standin.mkdir(parents=True, exist_ok=True)
            fake = standin / "mock.dol"
            fake.write_bytes(b"PurMark Emulation Benchmarks: GAMECUBE, VERSION 2\nSAME RUN CHECK\n")
            args.dol = str(fake)
        return cmd_standard(args, mock=True)
    if args.mode == "diagnostic":
        if not args.dol:
            args.dol = "unavailable"
        return cmd_diagnostic(args)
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
    return 2


if __name__ == "__main__":
    sys.exit(main())
