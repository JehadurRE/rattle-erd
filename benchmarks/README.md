# Benchmarks

Methodology: `generate.py` writes small (5 tables), medium (30) and
large (150 tables, 294 relations) SQL schemas. `run.py` times repeated
stdin runs (51, or 31 for large) and reports the median wall time
(process start + parse + layout + routing + write) and the SVG size.
Competitors (eralchemy, dbml-renderer, prisma-erd-generator) were not
installed on the build machine, so that column is "not measured" —
never estimated.

Measured 24 Dec 2026 on the build machine with the **v0.1.0
release binary** (`--proved --release`, 713,976 bytes, static-pie) —
the same medians as the v0.1.0 GitHub Release notes. Absolute times
vary by machine; re-running `run.py` on slower hardware gives
proportionally higher medians for the same binary.

| Input | rattle-erd median | SVG size | competitors |
|---|---|---|---|
| small (5 tables) | 0.61 ms | 13,191 B | not measured |
| medium (30 tables) | 15.43 ms | 110,280 B | not measured |
| large (150 tables) | 82.94 ms | 584,783 B | not measured |

Layout quality on the large schema (`--check`): 0 overlaps,
0 edges through tables, 0 crossings.
