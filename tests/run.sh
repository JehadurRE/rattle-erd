#!/bin/sh
# Build rattle-erd, diff every fixture against its golden SVG, and run
# CLI / filter / theme / error / fuzz regression checks.
set -eu
cd "$(dirname "$0")/.."

if [ -n "${RATTLE_RUN:-}" ]; then
    :
elif command -v rattle-run >/dev/null 2>&1; then
    RATTLE_RUN="$(command -v rattle-run)"
elif [ -x /workspace/rattle-toolchain/rattle-x86_64-linux/bin/rattle-run ]; then
    RATTLE_RUN=/workspace/rattle-toolchain/rattle-x86_64-linux/bin/rattle-run
elif [ -x "$HOME/workspace/rattle-toolchain/rattle-x86_64-linux/bin/rattle-run" ]; then
    RATTLE_RUN="$HOME/workspace/rattle-toolchain/rattle-x86_64-linux/bin/rattle-run"
elif [ -x "$HOME/.rattle/bin/rattle-run" ]; then
    RATTLE_RUN="$HOME/.rattle/bin/rattle-run"
else
    echo "error: rattle-run not found; set RATTLE_RUN to its path" >&2
    exit 1
fi

mkdir -p build
"$RATTLE_RUN" --build-only -o build/rattle-erd src/main.rt
BIN=./build/rattle-erd
fail=0
count=0
ok() { count=$((count+1)); echo "ok   $1"; }
bad() { count=$((count+1)); echo "FAIL $1"; fail=1; }

for src in tests/*.sql tests/*.dbml tests/*.prisma; do
    golden="${src%.*}.svg"
    out="$(mktemp /tmp/re-golden-XXXXXX.svg)"
    if "$BIN" "$src" -o "$out" 2>/dev/null && diff -q "$golden" "$out" >/dev/null; then
        ok "$src"
    else
        bad "$src (diff against $golden)"
        diff -u "$golden" "$out" | head -30 || true
    fi
    rm -f "$out"
done

# CLI smoke
printf 'CREATE TABLE a (id int PRIMARY KEY);\n' | "$BIN" - | grep -q '<svg' && ok "stdin '-'" || bad "stdin '-'"
printf 'CREATE TABLE a (id int PRIMARY KEY);\n' | "$BIN" | grep -q '<svg' && ok "stdin default" || bad "stdin default"
"$BIN" --help | grep -q 'USAGE' && ok "--help" || bad "--help"
"$BIN" --version | grep -q '0.1.0' && ok "--version" || bad "--version"
"$BIN" --check examples/blog.sql | grep -q '"tables":6' && ok "--check JSON" || bad "--check JSON"
"$BIN" --check examples/large-erp.sql | grep -q '"overlaps":0,"edges_through_tables":0' \
    && ok "--check large: no overlaps/through-edges" || bad "--check large"

# auto-detect + --from override
printf 'Table t { id int [pk] }\n' | "$BIN" - --check | grep -q '"format":"dbml"' && ok "detect dbml" || bad "detect dbml"
printf 'model T { id Int @id }\n' | "$BIN" - --check | grep -q '"format":"prisma"' && ok "detect prisma" || bad "detect prisma"
printf 'CREATE TABLE t (id int);\n' | "$BIN" - --from sql --check | grep -q '"format":"sql"' && ok "--from sql" || bad "--from sql"
if printf 'x' | "$BIN" - --from yaml 2>/tmp/re-err.txt; then bad "--from yaml accepted"; else ok "--from yaml rejected"; fi

# filters and display options
"$BIN" examples/saas.prisma --hide-fk-to Tenant --check | grep -q '"relations":4' \
    && ok "--hide-fk-to Tenant" || bad "--hide-fk-to Tenant"
"$BIN" examples/blog.sql --exclude 'post*' --check | grep -q '"tables":4' \
    && ok "--exclude glob" || bad "--exclude glob"
"$BIN" examples/blog.sql --include 'users,posts' --check | grep -q '"tables":2' \
    && ok "--include list" || bad "--include list"
"$BIN" examples/blog.sql --no-types | grep -q 'varchar' && bad "--no-types still shows types" || ok "--no-types"
"$BIN" examples/blog.sql --hide-columns-except-keys | grep -q 'more columns' \
    && ok "--hide-columns-except-keys" || bad "--hide-columns-except-keys"
"$BIN" examples/blog.sql --theme dark | grep -q '#141a22' && ok "--theme dark" || bad "--theme dark"
printf 'background = #101820\nheader = #7c2f4b\n' > /tmp/re-theme.txt
"$BIN" examples/blog.sql --theme /tmp/re-theme.txt | grep -q '#101820' \
    && ok "--theme file" || bad "--theme file"

# determinism
"$BIN" examples/ecommerce.dbml -o /tmp/re-a.svg
"$BIN" examples/ecommerce.dbml -o /tmp/re-b.svg
cmp -s /tmp/re-a.svg /tmp/re-b.svg && ok "deterministic output" || bad "deterministic output"

# content assertions: badges, crow's-foot, notes, groups
grep -q 'PK FK' tests/sql-junction.svg && ok "PK FK badge" || bad "PK FK badge"
grep -q 'All the widgets' tests/sql-comments-notes.svg && ok "table note tooltip" || bad "table note"
grep -q '>sales<' examples/ecommerce.svg && ok "TableGroup cluster label" || bad "TableGroup label"
grep -q 'app_users' tests/prisma-map.svg && ok "prisma @@map name" || bad "prisma @@map"

# errors: line:col, non-zero, no partial SVG, never a panic
if printf 'CREATE TABLE broken (\n' | "$BIN" - >/tmp/re-out.txt 2>/tmp/re-err.txt; then
    bad "unclosed CREATE TABLE accepted"
elif grep -q 'error: 1:' /tmp/re-err.txt && [ ! -s /tmp/re-out.txt ]; then
    ok "unclosed CREATE TABLE line:col error"
else
    bad "unclosed CREATE TABLE error unclear: $(cat /tmp/re-err.txt)"
fi
if printf '' | "$BIN" - 2>/tmp/re-err.txt; then bad "empty input accepted"; else ok "empty input rejected"; fi
if printf 'hello world\n' | "$BIN" - 2>/tmp/re-err.txt; then bad "garbage accepted"; else ok "garbage rejected"; fi
if "$BIN" examples/blog.sql -o /tmp/re.png 2>/tmp/re-err.txt; then
    bad "PNG accepted in v0.1.0"
elif grep -q 'not in v0.1.0' /tmp/re-err.txt; then
    ok "PNG clearly deferred"
else
    bad "PNG error unclear"
fi
if "$BIN" --bogus 2>/tmp/re-err.txt; then bad "unknown option accepted"; else ok "unknown option rejected"; fi

# fuzz: 140 malformed inputs across all three parsers, never a panic
python3 - <<'PYEOF'
import random, subprocess, sys
random.seed(20261224)
bin_ = "./build/rattle-erd"
seeds = [
    b"CREATE TABLE t (id int PRIMARY KEY, x text REFERENCES u(id));",
    b"Table t { id int [pk] user_id int [ref: > users.id] }",
    b"model T { id Int @id userId Int user User @relation(fields:[userId],references:[id]) }",
]
for trial in range(140):
    kind = trial % 4
    if kind == 0:
        data = bytes(random.randint(0, 255) for _ in range(random.randint(0, 3000)))
        args = [bin_, "-"]
    else:
        data = bytearray(seeds[kind - 1])
        for _ in range(random.randint(1, 12)):
            if data:
                data[random.randrange(len(data))] = random.randint(0, 255)
        if random.random() < 0.5 and data:
            data = data[: random.randrange(len(data))]
        args = [bin_, "-", "--from", ["sql", "dbml", "prisma"][kind - 1]]
    p = subprocess.run(args, input=bytes(data), capture_output=True, timeout=20)
    if p.returncode not in (0, 1, 2) or b"panic" in p.stderr.lower():
        print(f"FAIL fuzz trial {trial}: exit {p.returncode} {p.stderr[:200]!r}")
        sys.exit(1)
print("ok   fuzz 140 malformed inputs, no panics")
PYEOF
count=$((count+1))

echo "----"
if [ "$fail" = 0 ]; then
    echo "all $count tests passed"
else
    echo "FAILURES present ($count checks)"
    exit 1
fi
