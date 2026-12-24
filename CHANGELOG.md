# Changelog

## 0.1.0 — unreleased

First release: SQL DDL, DBML and Prisma schemas to crow's-foot ER
diagram SVG in 100% Rattle, zero dependencies, one static binary.

- Inputs with auto-detection and `--from sql|dbml|prisma`: SQL
  `CREATE TABLE` / `ALTER TABLE` foreign keys, composite keys, quoted
  and schema-qualified identifiers; DBML tables, settings, refs
  (`<`, `>`, `-`, `<>`), enums, TableGroups, Checks/TablePartials
  skipped with warnings; Prisma models, `@id`/`@@id`, `@unique`,
  `@relation`, enums, `@map`/`@@map`.
- Crow's-foot cardinality (one/many, optional via nullable FK),
  PK/FK/UK badges, table/column note tooltips.
- Deterministic BFS grid layout, orthogonal channel routing that
  avoids unrelated tables, self-reference loops.
- `--no-types`, `--hide-columns-except-keys`, `--include`/`--exclude`
  globs, `--hide-fk-to`, light/dark themes plus `--theme file`,
  stdin with `-`, `-o`, `--check` JSON report, `--version`/`--help`,
  `line:col` errors, never panics on malformed input.
