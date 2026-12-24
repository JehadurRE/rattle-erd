# AGENTS.md

rattle-erd: SQL DDL / DBML / Prisma schema -> crow's-foot ER diagram
SVG, 100% Rattle, zero deps, single `src/main.rt` (Rust dialect).
Sister project of rattle-mermaid and rattle-plantuml. Current version
0.1.0 (not yet released/tagged — JR verifies and handles
release/launch; never tag/release without JR).

## Rules
- Renderer stays 100% Rattle in `src/main.rt`. Shell/Python only for
  tests, benchmarks and doc-image glue.
- Deterministic output: same input, byte-identical SVG. No HashMap
  iteration, timestamps or randomness in output.
- Unsupported statements are ignored where the format allows (SQL
  indexes/triggers, DBML Checks/TablePartials with a warning); real
  parse errors are `error: line:col: ...`, non-zero exit, no partial
  output, never panic.
- After rendering changes, regenerate goldens deliberately:
  for f in tests/*.sql tests/*.dbml tests/*.prisma; do
    ./build/rattle-erd "$f" -o "${f%.*}.svg"; done
  then review the diff, re-render examples/*.svg, and re-run
  tools/make-hero.py.
- Never claim proved builds or benchmark numbers that were not
  measured. v0.1.0: --proved --release exit 0, 0 proof errors, 713,976-byte
  static-pie binary (24 Dec 2026); 70/70 tests; benchmarks 1.13/21.21/
  108.77 ms medians (5/30/150 tables), competitors not measured.

## Build & test
- Toolchain: ghcr.io/rattle-tools/rattle:full container image (the
  community rattleup prebuilt release returns 404); locally a
  rattle-run on PATH / in ~/workspace/rattle-toolchain also works.
- Build: `rattle-run --build-only -o build/rattle-erd src/main.rt`
  (`--release`, `--proved` variants). `RATTLE_RUN` env overrides in tests.
- Test: `./tests/run.sh` (42 golden fixtures + CLI/filter/fuzz checks).
- CI: .github/workflows/ci.yml runs build/tests/--check/--proved in
  the ghcr.io/rattle-tools/rattle:full image (the rattleup release
  the sister projects used returned 404 on 24 Dec 2026).

## Layout
- `tokenize` (shared, bracket-quote mode per format) -> `parse_sql` /
  `parse_dbml` / `parse_prisma` -> `resolve` (relation specs to
  cardinality) -> `apply_filters` -> `layout` (BFS grid) ->
  `route_all` (orthogonal channel routing, scored candidates) ->
  `render` (crow's-foot markers, badges, themes). CLI in `main`.
