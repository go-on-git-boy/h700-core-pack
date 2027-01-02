#!/usr/bin/env python3
"""Summarize deep pngc-bench.json files. Host timings are not performance."""
import json
import sys
from pathlib import Path

def load(path):
    with open(path) as f:
        return json.load(f)

def mean(values):
    return sum(values) / len(values) if values else 0.0

def summarize(path):
    data = load(path)
    deep = data.get("deep") or {}
    samples = data.get("samples") or []
    draws = [s.get("gx_draws", 0) for s in samples]
    blocks = sum(s.get("jit_blocks", 0) for s in samples)
    helpers = deep.get("helpers") or {}
    def helper_count(*names):
        total = 0
        for name in names:
            total += (helpers.get(name) or {}).get("count", 0)
        return total
    slow = helper_count("SlowRead", "slow_read", "SlowWrite", "slow_write")
    interp = helper_count("InterpFallback", "interp_fallback")
    hot = deep.get("hottest_blocks") or []
    hist = deep.get("fifo_batch_hist") or {}
    hist_total = sum(hist.values()) or 1
    print(path)
    print("  fields", data.get("fields"), "samples", len(samples), "unique_blocks", deep.get("jit_unique_blocks"))
    print("  draws_per_field mean %.2f min %s max %s" % (
        mean(draws), min(draws) if draws else 0, max(draws) if draws else 0))
    print("  jit_blocks_total", blocks)
    print("  slowmem_calls", slow, "interp_fallback_calls", interp)
    if blocks:
        print("  slowmem_per_block %.6f interp_per_block %.6f" % (slow / blocks, interp / blocks))
    print("  fifo_batch_hist", hist)
    print("  fifo_batch_share", {k: round(v / hist_total, 4) for k, v in hist.items()})
    print("  hottest:")
    for block in hot[:8]:
        print("   ", block.get("addr"), "execs", block.get("execs"), "guest_insts", block.get("guest_insts"))

def main():
    roots = [Path(p) for p in sys.argv[1:]]
    if not roots:
        raise SystemExit("usage: summarize_profile.py DIR [DIR...]")
    for root in roots:
        files = sorted(root.glob("**/pngc-bench.json"))
        if root.is_file():
            files = [root]
        for path in files:
            summarize(path)

if __name__ == "__main__":
    main()
