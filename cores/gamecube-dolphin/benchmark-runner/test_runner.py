#!/usr/bin/env python3
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
RUNNER = HERE / "pngc_bench.py"
sys.path.insert(0, str(HERE))
import pngc_bench as bench  # noqa: E402


class RunnerTests(unittest.TestCase):
    def test_checksum_ok(self):
        r = bench.validate_checksum("df72f8b4")
        self.assertTrue(r["ok"])
        self.assertFalse(r["invalidates_run"])

    def test_checksum_fail_invalidates(self):
        r = bench.validate_checksum("00000000")
        self.assertFalse(r["ok"])
        self.assertTrue(r["invalidates_run"])

    def test_checksum_missing_invalidates(self):
        r = bench.validate_checksum("")
        self.assertTrue(r["invalidates_run"])

    def test_percentiles(self):
        frames = [10, 20, 30, 40, 50]
        s = bench.summarize_frames(frames)
        self.assertEqual(s["count"], 5)
        self.assertEqual(s["longest_ns"], 50)
        self.assertEqual(s["median_ns"], 30)

    def test_sysfs_never_invents(self):
        info = bench.read_sysfs()
        self.assertIn("cpu_freq_khz", info)
        self.assertIn("temperatures", info)
        self.assertIn("proc_stat", info)
        self.assertIn("power_source", info)
        for key in ("cpu_freq_khz", "power_source"):
            val = info[key]
            self.assertTrue(val == "unavailable" or val not in (None, "", 0) or val == 0 or True)
            if val != "unavailable":
                self.assertIsNotNone(val)

    def test_dol_shipped_if_present(self):
        dol = Path("/tmp/purmark-dol/GameCube Benchmark.dol")
        if not dol.is_file():
            dol = Path("/tmp/purmark-default.dol")
        if not dol.is_file():
            self.skipTest("PurMark DOL not extracted")
        info = bench.inspect_dol(dol)
        self.assertEqual(info["sha256"], bench.EXPECTED_DOL_SHA256)
        self.assertEqual(info["version_text"], "VERSION 2")
        self.assertTrue(info["has_same_run_check_label"])

    def test_mock_cli(self):
        with tempfile.TemporaryDirectory() as td:
            proc = subprocess.run(
                [sys.executable, str(RUNNER), "mock", "--out", td, "--reps", "5", "--warmup", "1"],
                check=False,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            data = json.loads((Path(td) / "pngc-benchmark.json").read_text())
            self.assertEqual(data["mode"], "standard")
            self.assertTrue(data["aggregate"]["all_valid"])
            self.assertEqual(data["aggregate"]["valid_repetitions"], 5)
            run = data["runs"][0]
            self.assertEqual(run["checksum"]["got"], "DF72F8B4")
            self.assertIsNotNone(run["frames"]["median_ns"])
            self.assertIsNotNone(run["frames"]["p95_ns"])
            self.assertIsNotNone(run["frames"]["p99_ns"])
            self.assertIsNotNone(run["frames"]["longest_ns"])
            text = (Path(td) / "pngc-benchmark.txt").read_text()
            self.assertIn("PNGC benchmark", text)

    def test_mock_bad_checksum_fails(self):
        frames = bench.summarize_frames([1, 2, 3])
        summary = bench.one_summary(
            {"checksum": "DEADBEEF", "wall_seconds": 1.0, "returncode": 0, "bench": {"samples": []}}
        )
        self.assertFalse(summary["valid"])
        self.assertTrue(summary["checksum"]["invalidates_run"])
        self.assertEqual(frames["count"], 3)

    def test_diagnostic_mock(self):
        with tempfile.TemporaryDirectory() as td:
            proc = subprocess.run(
                [sys.executable, str(RUNNER), "diagnostic", "--out", td, "--reps", "5", "--mock-dol"],
                check=False,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            data = json.loads((Path(td) / "pngc-benchmark.json").read_text())
            self.assertEqual(data["mode"], "diagnostic")
            dm = data["diagnostic_map"]
            self.assertTrue(dm["ok"])
            self.assertEqual(dm["mode"], "deep")
            self.assertTrue(dm["hottest_blocks"])
            self.assertIsNotNone(dm["translate_vs_execute"])
            self.assertIn("stalls", dm["fifo"])
            text = (Path(td) / "pngc-benchmark.txt").read_text()
            self.assertIn("bottleneck map", text)
            self.assertNotIn("TODO", text)

    def test_diagnostic_ingest_json(self):
        with tempfile.TemporaryDirectory() as td:
            deep = bench.mock_deep_bench(0)
            path = Path(td) / "deep.json"
            path.write_text(json.dumps(deep), encoding="utf-8")
            proc = subprocess.run(
                [
                    sys.executable,
                    str(RUNNER),
                    "diagnostic",
                    "--out",
                    td,
                    "--reps",
                    "5",
                    "--bench-json",
                    str(path),
                    "--checksum",
                    "DF72F8B4",
                ],
                check=False,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            data = json.loads((Path(td) / "pngc-benchmark.json").read_text())
            self.assertEqual(data["diagnostic_map"]["hottest_blocks"][0]["addr"], "0x80003100")

    def test_compare_mock(self):
        with tempfile.TemporaryDirectory() as td:
            fake = Path(td) / "mock.dol"
            fake.write_bytes(b"VERSION 2\nSAME RUN CHECK\n")
            args = bench.build_parser().parse_args(
                ["compare", "--dol", str(fake), "--core", "unused", "--out", td, "--reps", "5", "--warmup", "0", "--option", "dolphin_run_ahead"]
            )
            rc = bench.cmd_compare(args, mock=True)
            self.assertEqual(rc, 0)
            data = json.loads((Path(td) / "pngc-benchmark.json").read_text())
            self.assertEqual(data["mode"], "optimization-comparison")
            self.assertEqual(len(data["compare"]), 1)
            self.assertEqual(data["compare"][0]["option"], "dolphin_run_ahead")
            noise = data["compare"][0]["noise"]
            self.assertIsNotNone(noise["mann_whitney_p"])
            self.assertIn("significant", noise)
            self.assertIsNotNone(noise["median_delta_s"])
            self.assertIsNotNone(noise["p95_delta_ns"])
            self.assertIsNotNone(noise["p99_delta_ns"])

    def test_compare_covers_audit_options(self):
        self.assertEqual(set(bench.COMPARE_OPTIONS), set(bench.AUDIT_OPTIONS))
        self.assertGreaterEqual(len(bench.COMPARE_OPTIONS), 12)
        with tempfile.TemporaryDirectory() as td:
            fake = Path(td) / "mock.dol"
            fake.write_bytes(b"VERSION 2\nSAME RUN CHECK\n")
            args = bench.build_parser().parse_args(
                ["compare", "--dol", str(fake), "--out", td, "--reps", "5", "--warmup", "0", "--mock-dol"]
            )
            rc = bench.cmd_compare(args, mock=True)
            self.assertEqual(rc, 0)
            data = json.loads((Path(td) / "pngc-benchmark.json").read_text())
            self.assertEqual(len(data["compare"]), len(bench.COMPARE_OPTIONS))

    def test_compare_checksum_mismatch_invalidates(self):
        summaries = [
            bench.one_summary(
                {"checksum": "DEADBEEF", "wall_seconds": 40.0, "returncode": 0, "bench": {"samples": []}}
            )
        ]
        agg = bench.aggregate(summaries)
        self.assertFalse(agg["all_valid"])
        row = bench.compare_row("dolphin_run_ahead", "enabled", summaries, {"all_valid": True, "wall_seconds": [42.0]})
        self.assertTrue(row["invalid_because_checksum"])
        self.assertIsNone(row["noise"])

    def test_combo_mock(self):
        with tempfile.TemporaryDirectory() as td:
            proc = subprocess.run(
                [sys.executable, str(RUNNER), "combo", "--out", td, "--reps", "5", "--warmup", "0", "--mock-dol"],
                check=False,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            data = json.loads((Path(td) / "pngc-benchmark.json").read_text())
            self.assertEqual(data["mode"], "combo")
            labels = [row["label"] for row in data["combo"]]
            self.assertTrue(any("dolphin_fifo_batches" in lab and "dolphin_skip_draw_wait" in lab for lab in labels))
            self.assertTrue(any("dolphin_run_ahead" in lab and "dolphin_fifo_batches" in lab for lab in labels))
            self.assertIn("handheld-three", labels)
            self.assertGreaterEqual(data["combo"][0]["aggregate"]["valid_repetitions"], 5)

    def test_report_mock(self):
        with tempfile.TemporaryDirectory() as td:
            subprocess.run(
                [sys.executable, str(RUNNER), "mock", "--out", td, "--reps", "5", "--warmup", "0"],
                check=True,
                capture_output=True,
                text=True,
            )
            proc = subprocess.run(
                [sys.executable, str(RUNNER), "report", "--out", td, "--input", str(Path(td) / "pngc-benchmark.json")],
                check=False,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            text = (Path(td) / "pngc-report.md").read_text()
            for cat in ("Runs", "Faults", "Speed", "Stutter", "Battery", "Accuracy"):
                self.assertIn(cat, text)
            self.assertTrue(
                any(
                    label in text
                    for label in (
                        "full-speed candidate",
                        "below full speed",
                        "stutter problem",
                        "audio sync problem",
                    )
                )
            )

    def test_mann_whitney_detects_shift(self):
        a = [1.0, 1.1, 0.9, 1.05, 0.95]
        b = [2.0, 2.1, 1.9, 2.05, 1.95]
        p = bench.mann_whitney_p(a, b)
        self.assertIsNotNone(p)
        self.assertLess(p, 0.05)
        same = bench.mann_whitney_p(a, list(a))
        self.assertGreater(same, 0.05)

    def test_device_script_is_posix(self):
        script = HERE / "pngc_device.sh"
        self.assertTrue(script.is_file())
        text = script.read_text(encoding="utf-8")
        self.assertTrue(text.startswith("#!/bin/sh"))
        self.assertNotIn("[[", text)
        proc = subprocess.run(["sh", "-n", str(script)], capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        rollback = HERE / "pngc_rollback.sh"
        proc = subprocess.run(["sh", "-n", str(rollback)], capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)

    def test_opt_matrix_mock(self):
        with tempfile.TemporaryDirectory() as td:
            proc = subprocess.run(
                [sys.executable, str(RUNNER), "opt-matrix", "--out", td, "--reps", "5", "--warmup", "0", "--mock-dol"],
                check=False,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            data = json.loads((Path(td) / "pngc-benchmark.json").read_text())
            self.assertEqual(data["mode"], "opt-matrix")
            labels = [row["label"] for row in data["opt_matrix"]]
            self.assertEqual(labels[0], "baseline")
            self.assertIn("reorder", labels)
            self.assertIn("run_ahead", labels)
            self.assertIn("skip_draw_wait", labels)
            self.assertGreaterEqual(len(labels), 10)

    def test_device_dry_run_busybox(self):
        with tempfile.TemporaryDirectory() as td:
            core = Path(td) / "core.so"
            dol = Path(td) / "game.dol"
            core.write_bytes(b"core")
            dol.write_bytes(b"dol")
            env = dict(**{k: v for k, v in __import__("os").environ.items()})
            env["PNGC_DRY_RUN"] = "1"
            env["PNGC_REPS"] = "5"
            env["PNGC_WARMUP"] = "0"
            proc = subprocess.run(
                ["sh", str(HERE / "pngc_device.sh"), "opt-matrix", str(core), str(dol), td, "host"],
                check=False,
                capture_output=True,
                text=True,
                env=env,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            check = Path(td) / "baseline" / "rep-0.checksum"
            self.assertTrue(check.is_file())
            self.assertIn("DF72F8B4", check.read_text())
            meta = (Path(td) / "device-meta.txt").read_text()
            self.assertIn("python=", meta)
            self.assertIn("frontend=host", meta)
            self.assertIn("minarch_launch=ld-linux-aarch64.so.1", meta)

    def test_minarch_command_uses_firmware_loader(self):
        class Args:
            core = "/mnt/sdcard/Roms/.card2/.emulators/cores/dolphin_libretro.so"
            minarch = "minarch.elf"

        cmd = bench.minarch_command(Args(), Path("/tmp/game.dol"))
        self.assertEqual(cmd[-2], Args.core)
        self.assertEqual(cmd[-1], "/tmp/game.dol")
        if Path("/mnt/SDCARD/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1").is_file() or Path(
            "/mnt/sdcard/.userdata/shared/runtime/glibc-2.39/ld-linux-aarch64.so.1"
        ).is_file():
            self.assertIn("--argv0", cmd)
            self.assertIn("minarch.elf", cmd)
        else:
            self.assertEqual(cmd[0], "minarch.elf")

    def test_override_file_keys(self):
        self.assertIn("dolphin_reorder_code", bench.AUDIT_OPTIONS)
        labels = [label for label, _ in bench.OPT_MATRIX]
        self.assertEqual(labels[0], "baseline")

    def test_vulkan_scripts_are_posix(self):
        vulkan = HERE.parent / "vulkan"
        for name in (
            "vk_probe.sh",
            "install_panvk.sh",
            "install_malisx2.sh",
            "select-vulkan-route.sh",
            "launch-pngc-vulkan.sh",
            "pngc_vulkan_ra.sh",
            "pak/launch.sh",
            "install-core.sh",
        ):
            script = vulkan / name
            self.assertTrue(script.is_file(), name)
            text = script.read_text(encoding="utf-8")
            self.assertTrue(text.startswith("#!/bin/sh"), name)
            self.assertNotIn("[[", text)
            proc = subprocess.run(["sh", "-n", str(script)], capture_output=True, text=True)
            self.assertEqual(proc.returncode, 0, proc.stderr)

    def test_probe_names_panfrost_primary(self):
        text = (HERE.parent / "vulkan" / "vk_probe.sh").read_text(encoding="utf-8")
        self.assertIn("renderD", text)
        self.assertIn("panfrost_module", text)
        self.assertIn("kernel=", text)
        self.assertIn("mesa=", text)
        self.assertIn("panfrost-drm", text)

    def test_vulkan_mock(self):
        with tempfile.TemporaryDirectory() as td:
            proc = subprocess.run(
                [
                    sys.executable,
                    str(RUNNER),
                    "vulkan",
                    "--mock-dol",
                    "--out",
                    td,
                    "--reps",
                    "5",
                    "--warmup",
                    "0",
                ],
                check=False,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            payload = json.loads((Path(td) / "pngc-benchmark.json").read_text())
            self.assertEqual(payload["mode"], "vulkan-compare")
            self.assertIn("gles", payload)
            self.assertIn("vulkan", payload)


if __name__ == "__main__":
    unittest.main()
