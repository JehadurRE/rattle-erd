# rattle-erd

**SQL, DBML and Prisma schemas to crow's-foot ER diagrams — without
Python, Graphviz, Node or Chromium.**

A zero-dependency ER diagram renderer written in 100%
[Rattle](https://github.com/anthropics/rattle) — one source file
(`src/main.rt`), compiled to a ~0.7 MB static binary. Point it at a
schema file, get a clean deterministic SVG you can commit to your repo.
Sister project of [rattle-mermaid](https://github.com/JehadurRE/rattle-mermaid)
and [rattle-plantuml](https://github.com/JehadurRE/rattle-plantuml).

![rattle-erd: SQL schema on the left, the rendered crow's-foot ER diagram on the right](docs/hero.svg)

## Why

ER diagrams from code usually drag in a heavy runtime: eralchemy needs
Python + Graphviz, BurntSushi's `erd` needs Haskell + Graphviz,
dbml-renderer is Node + viz.js, and prisma-erd-generator has tracked
dropping Puppeteer/Chromium (~449 MB of packages plus ~597 MB of
Chromium, ~2 s cold render on a 148-entity schema). rattle-erd is one
static binary that reads all three schema languages and writes SVG
directly:

| | eralchemy | erd | dbml-renderer | prisma-erd-generator | **rattle-erd** |
|---|---|---|---|---|---|
| Runtime deps | Python + Graphviz | Haskell + Graphviz | Node + viz.js | Node + Puppeteer/Chromium | **none** |
| Inputs | SQLAlchemy / SQL | `.er` files | DBML | Prisma | **SQL DDL, DBML, Prisma** |
| Install | pip + system Graphviz | cabal/stack + Graphviz | npm | npm (~1 GB with Chromium) | **one ~0.7 MB binary** |
| Output | Graphviz formats | Graphviz formats | SVG | SVG/PNG/PDF | **SVG** |
| Deterministic | layout by Graphviz | layout by Graphviz | layout by viz.js | layout by mermaid | **byte-identical, own layout** |
| Safety | — | — | — | — | **`--proved` build, 0 proof errors** |

## Install

Prebuilt binary (Linux x86-64, checksum-verified; available with the
v0.1.0 release):

```sh
curl -fsSL https://raw.githubusercontent.com/JehadurRE/rattle-erd/main/install.sh | sh
```

That installs `rattle-erd` into `~/.local/bin` (override with
`INSTALL_DIR`; pin a tag with `RATTLE_ERD_VERSION=v0.1.0`).

From source, with the Rattle toolchain container image (the same
`ghcr.io/rattle-tools/rattle:full` image CI uses; the community
rattleup prebuilt release the sister projects used is no longer
downloadable):

```sh
git clone https://github.com/JehadurRE/rattle-erd
cd rattle-erd
mkdir -p build
docker run --rm --user root -e HOME=/tmp -v "$PWD:/src" -w /src \
  --entrypoint sh ghcr.io/rattle-tools/rattle:full -c \
  'rattle-build --proved --release -o /src/build/rattle-erd src/main.rt'
./build/rattle-erd --version
```

Docker (no published image yet — build the binary first as above,
then the `FROM scratch` image copies it in):

```sh
cp build/rattle-erd ./rattle-erd
docker build -t rattle-erd .
docker run --rm -i rattle-erd - < schema.sql > erd.svg
```

## Quick start

```sh
rattle-erd schema.sql -o erd.svg          # SQL DDL
rattle-erd schema.dbml --theme dark > erd.svg
cat schema.prisma | rattle-erd - > erd.svg
rattle-erd --check schema.sql             # JSON report for CI
```

SQL in:

```sql
CREATE TABLE users (
  id bigint PRIMARY KEY,
  email varchar(255) UNIQUE NOT NULL,
  display_name text NOT NULL
);
CREATE TABLE posts (
  id bigint PRIMARY KEY,
  author_id bigint NOT NULL REFERENCES users(id),
  title text NOT NULL
);
```

DBML in:

```dbml
Table users {
  id int [pk]
  email varchar [unique, not null]
}
Table posts {
  id int [pk]
  author_id int [not null, ref: > users.id]
  title varchar
}
```

Prisma in:

```prisma
model User {
  id    Int    @id
  email String @unique
  posts Post[]
}
model Post {
  id       Int  @id
  authorId Int
  author   User @relation(fields: [authorId], references: [id])
}
```

All three render the same crow's-foot diagram: PK/FK/UK badges, a bar
for "one", a crow's foot for "many", and a circle when the foreign key
is nullable (optional). Format is auto-detected from the extension,
then the content; override with `--from sql|dbml|prisma`.

## Gallery

| Blog (SQL) | E-commerce (DBML, TableGroups) | SaaS (Prisma) |
|---|---|---|
| ![Blog schema ERD](examples/blog.svg) | ![E-commerce schema ERD with group clusters](examples/ecommerce.svg) | ![SaaS Prisma schema ERD](examples/saas.svg) |

| Dark theme | 36-table ERP schema | Keys-only overview |
|---|---|---|
| ![Blog schema, dark theme](examples/blog-dark.svg) | ![36-table schema](examples/large-erp.svg) | ![Keys-only compact view](examples/large-erp-keys.svg) |

Filtering tenant links out of a multi-tenant schema
(`--hide-fk-to Tenant`): [`examples/saas-no-tenant.svg`](examples/saas-no-tenant.svg).

## Options

```
rattle-erd [OPTIONS] [input.sql|input.dbml|input.prisma|-]

  -o, --output <f>          write SVG to <f> instead of stdout
      --from <fmt>          sql | dbml | prisma (default: auto-detect)
      --theme <t>           light (default) | dark | theme file
      --no-types            hide column types
      --hide-columns-except-keys
                            compact overview: only PK/FK/UK columns
      --include <glob>      only matching tables (repeatable)
      --exclude <glob>      drop matching tables (repeatable)
      --hide-fk-to <table>  hide FK links to a table (repeatable)
      --check               JSON report: tables, relations, overlaps,
                            edges through tables, crossings
  -h, --help  -v, --version
```

A theme file is `key = #hex` lines (`background`, `header`,
`header-text`, `box`, `border`, `text`, `muted`, `edge`, `accent`).

`--check` is built for CI — it parses, lays out, routes, and reports
layout quality as JSON:

```sh
$ rattle-erd --check examples/large-erp.sql
{"ok":true,"format":"sql","tables":36,"columns":228,"relations":60,"overlaps":0,"edges_through_tables":0,"crossings":0,"width":1805.6,"height":1458,"warnings":[]}
```

## Supported syntax (v0.1.0)

**SQL DDL** (PostgreSQL / MySQL / SQLite common syntax):
`CREATE TABLE` with parameterized and array types (`varchar(255)`,
`numeric(10,2)`, `text[]`, `timestamp with time zone`), inline and
table-level `PRIMARY KEY`, `FOREIGN KEY … REFERENCES`, `UNIQUE`,
`NOT NULL`, composite keys, `ALTER TABLE … ADD CONSTRAINT … FOREIGN
KEY`, `ADD COLUMN`, schema-qualified and quoted identifiers
(`"x"`, `` `x` ``, `[x]`), `COMMENT ON TABLE/COLUMN` as tooltips, and
comments. Unsupported statements (`CREATE INDEX`, triggers, views,
inserts…) are ignored, not errors. A referenced-but-undefined table is
shown as a stub with a warning.

**DBML**: `Table` (with `as` alias and `[headercolor: …]`,
`[note: …]`), column settings `[pk, unique, not null, note, default,
ref: …]`, inline refs and `Ref:` / named `Ref name:` / `Ref name { }`
with `<`, `>`, `-`, `<>`, `Enum` (rendered as a type name),
`TableGroup` as a labelled cluster, `Project`, quoted names, and
`//` / `/* */` comments. `Checks` and `TablePartials` are skipped with
a warning instead of crashing.

**Prisma**: `model` blocks, scalar and enum fields, optional (`?`) and
list (`[]`) fields, `@id`, `@@id`, `@unique`, `@@unique`,
`@relation(fields:, references:)` including named and self relations,
implicit many-to-many, `@map` / `@@map` names, and
`datasource` / `generator` / `enum` blocks.

**Layout**: deterministic — related tables are placed near each other
(BFS over the relation graph into a grid), edges are orthogonal and
routed through the channels between tables so they do not pass through
unrelated tables, self-references loop over the top, and parallel
edges are staggered. Same input, byte-identical SVG.

## Benchmarks

Median wall time (process start + parse + layout + route + write)
of the **v0.1.0 release binary** (`--proved --release`), measured
24 Dec 2026 on the build machine — the same numbers as the v0.1.0
GitHub Release notes; see [`benchmarks/`](benchmarks/README.md):

| Input | rattle-erd median | SVG size | eralchemy / dbml-renderer |
|---|---|---|---|
| small (5 tables) | **0.61 ms** | 13,191 B | not measured |
| medium (30 tables) | **15.43 ms** | 110,280 B | not measured |
| large (150 tables, 294 relations) | **82.94 ms** | 584,783 B | not measured |

Binary: 713,976 bytes, static-pie, zero dependencies. Competitor
numbers are honestly **not measured** (not installed on the build
machine) rather than estimated.

## Honest limits

- SVG only in v0.1.0; PNG is planned, not present (`-o out.png` says so).
- Layout is a deterministic grid, not a force-directed editor: very
  large schemas stay readable and edges avoid tables, but you cannot
  drag boxes or pin positions yet.
- DBML `TablePartials` are not expanded and `Checks` are not rendered
  (both warn); DBML `indexes` blocks do not add badges.
- SQL: only DDL is read — no live-database introspection, no
  `CREATE TABLE AS` column inference, and exotic dialect syntax may be
  ignored rather than modelled.
- Prisma: composite `type` blocks and `@db.*` native types are not
  modelled beyond the field type name.
- One input file per run (stdin with `-` or no argument).

## Development

```sh
./tests/run.sh   # build + 42 golden fixtures + CLI/filter/fuzz checks
```

After rendering changes, regenerate goldens deliberately and review
the diff:

```sh
for f in tests/*.sql tests/*.dbml tests/*.prisma; do
  ./build/rattle-erd "$f" -o "${f%.*}.svg"
done
python3 tools/make-hero.py
```

CI builds, runs the tests, `--check`s every fixture and example, and
verifies the `--proved` build.

## License

MIT — see [LICENSE](LICENSE).
