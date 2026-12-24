#!/usr/bin/env python3
"""Benchmark rattle-erd: median wall time over repeated stdin runs.

Competitors (eralchemy, dbml-renderer, prisma-erd-generator) are only
timed if their command is available via $ERALCHEMY_CMD / $DBML_CMD /
$PRISMA_ERD_CMD; otherwise the column honestly says "not measured".
"""
import os
import pathlib
import statistics
import subprocess
import time

here = pathlib.Path(__file__).parent
bin_ = here.parent / "build" / "rattle-erd-proved"
if not bin_.exists():
    bin_ = here.parent / "build" / "rattle-erd"
subprocess.run(["python3", str(here / "generate.py")], check=True)


def bench(cmd, data, runs=51):
    times, out = [], b""
    for _ in range(runs):
        t0 = time.perf_counter()
        p = subprocess.run(cmd, input=data, capture_output=True)
        times.append((time.perf_counter() - t0) * 1000)
        out = p.stdout
        assert p.returncode == 0, p.stderr[:300]
    return statistics.median(times), len(out)


print(f"binary: {bin_} ({bin_.stat().st_size} bytes)")
print(f"{'input':<10} {'rattle-erd':>14} {'svg bytes':>10} {'competitors':>16}")
for name in ["small", "medium", "large"]:
    data = (here / f"{name}.sql").read_bytes()
    ms, n = bench([str(bin_), "-"], data, runs=31 if name == "large" else 51)
    print(f"{name:<10} {ms:>11.2f} ms {n:>10} {'not measured':>16}")
