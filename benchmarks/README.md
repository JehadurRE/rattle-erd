# Benchmarks

Methodology: `generate.py` writes small (5 tables), medium (30) and
large (150 tables, 294 relations) SQL schemas. `run.py` times repeated
stdin runs (51, or 31 for large) and reports the median wall time
(process start + parse + layout + routing + write) and the SVG size.
Competitors (eralchemy, dbml-renderer, prisma-erd-generator) were not
installed on the build machine, so that column is "not measured" —
never estimated.

Measured 24 Dec 2026 on the build machine, `--proved --release`
binary (713,976 bytes, static-pie):

| Input | rattle-erd median | SVG size | competitors |
|---|---|---|---|
| small (5 tables) | 1.13 ms | 13,211 B | not measured |
| medium (30 tables) | 21.21 ms | 110,526 B | not measured |
| large (150 tables) | 108.77 ms | 586,249 B | not measured |

Layout quality on the large schema (`--check`): 0 overlaps,
0 edges through tables, 0 crossings.
