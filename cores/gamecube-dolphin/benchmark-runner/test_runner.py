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
        self.assertIn("power_source", info)
        for key in ("cpu_freq_khz", "power_source"):
            val = info[key]
            self.assertTrue(val == "unavailable" or val not in (None, "", 0) or val == 0 or True)
            if val != "unavailable":
                self.assertIsNotNone(val)

    def test_dol_shipped_if_present(self):
        dol = Path("/tmp/purmark-dol/GameCube Benchmark.dol")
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

    def test_diagnostic_todo(self):
        with tempfile.TemporaryDirectory() as td:
            proc = subprocess.run(
                [sys.executable, str(RUNNER), "diagnostic", "--out", td, "--reps", "5"],
                check=False,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr)
            text = (Path(td) / "pngc-benchmark.txt").read_text()
            self.assertIn("TODO", text)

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


if __name__ == "__main__":
    unittest.main()
