#!/usr/bin/env python3
"""Generate small (5), medium (30) and large (150) table SQL schemas."""
import pathlib

here = pathlib.Path(__file__).parent


def schema(n_tables: int) -> str:
    lines = []
    for i in range(n_tables):
        cols = [
            "id bigint PRIMARY KEY",
            "code varchar(40) UNIQUE NOT NULL",
            "name text NOT NULL",
            "amount numeric(12,2)",
            "created_at timestamptz NOT NULL DEFAULT now()",
        ]
        if i > 0:
            cols.append(f"parent_id bigint REFERENCES t{i-1}(id)")
        if i > 4:
            cols.append(f"owner_id bigint NOT NULL REFERENCES t{i-5}(id)")
        lines.append(f"CREATE TABLE t{i} ({', '.join(cols)});")
    return "\n".join(lines) + "\n"


for name, n in [("small", 5), ("medium", 30), ("large", 150)]:
    (here / f"{name}.sql").write_text(schema(n))
    print(name, n, "tables")
