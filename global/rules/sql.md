---
paths:
  - "**/*.sql"
  - "**/dbt_project.yml"
  - "**/models/**/*.yml"
  - "**/macros/**/*.sql"
---
# SQL: PostgreSQL 16 with PostGIS 3.5, Snowflake, dbt (dbt version not pinned in repos)

- Don't write `x NOT IN (subquery)` when the subquery can return NULL. With no match and one NULL, the
  result is NULL, so rows vanish. Use NOT EXISTS.
- Compare nullable columns with IS DISTINCT FROM or IS NOT DISTINCT FROM. Plain `=` and `<>` return NULL
  when either side is NULL.
- Store instants in timestamptz. Plain timestamp silently ignores any zone in the input string.
- Know that timestamptz keeps no zone: input is converted to UTC and the original zone is lost. Add a zone
  column if you need it back.
- Convert zones on purpose: `timestamptz AT TIME ZONE 'Zone'` gives a local timestamp without zone, and
  `timestamp AT TIME ZONE 'Zone'` treats the input as that zone's time and returns timestamptz.
- Know that integer `/` truncates toward zero (5/2 = 2, -5/2 = -2). Cast one operand to numeric for fractions.
- Use text unless a length rule is required. varchar(n) has no speed gain, it only adds a length check on write.
- Use `GENERATED ALWAYS AS IDENTITY` for new keys. ALWAYS rejects explicit values unless OVERRIDING
  SYSTEM VALUE is given. BY DEFAULT lets explicit values win.
- Use RETURNING to read generated keys or the upserted row in the same statement. It returns only rows
  actually inserted or updated.
- Write upserts as `INSERT ... ON CONFLICT (cols) DO UPDATE SET c = EXCLUDED.c`. EXCLUDED is the proposed
  row, and the bare column name is the existing row.
- Expect spurious unique violations from ON CONFLICT while CREATE INDEX CONCURRENTLY or REINDEX
  CONCURRENTLY runs on a unique index of that table.
- Don't assume a CTE is an optimization fence. A WITH query referenced once is inlined, and one referenced
  more than once is materialized. Set MATERIALIZED or NOT MATERIALIZED to force either.
- Always add ORDER BY on a unique key before LIMIT or OFFSET. Without it the returned subset is unpredictable.
- Prefer keyset pagination (`WHERE key > last ORDER BY key LIMIT n`) for deep pages. OFFSET still computes
  the rows it skips.
- Put `CREATE INDEX CONCURRENTLY` in its own migration with `-- +goose NO TRANSACTION` above it. It cannot
  run inside a transaction block.
- Drop an INVALID index left by a failed CONCURRENTLY build, then retry.
- Keep `ALTER TYPE ... ADD VALUE` out of the transaction that uses the new value: the value cannot be used
  until commit. Goose wraps each file in a transaction by default, so split the enum add and its use into
  separate files.
- Add a column with a constant DEFAULT in one step, since that needs no rewrite. A volatile default such as
  random() rewrites the whole table.
- Add NOT NULL through a validated `CHECK (col IS NOT NULL)` first. SET NOT NULL otherwise scans the table
  under an ACCESS EXCLUSIVE lock, and a valid CHECK lets it skip the scan.
- Wrap PL/pgSQL bodies in `-- +goose StatementBegin` and `-- +goose StatementEnd`, or goose splits on the
  inner semicolons.
- Declare the SRID on every spatial column, as in `geography(Point,4326)` or `geometry(Point,4326)`. A bare
  geometry gets SRID 0.
- Pick geography when you need meters. ST_Distance and ST_DWithin on geography use meters. Geometry uses the
  SRID's units, so use a projected SRID for metric work.
- Don't double-quote Snowflake identifiers. Unquoted names resolve to UPPERCASE, and `"id"` is a different,
  case-sensitive name from `ID`.
- Check the TIMESTAMP default before casting. TIMESTAMP is TIMESTAMP_NTZ unless TIMESTAMP_TYPE_MAPPING says
  otherwise. LTZ displays in the session TIMEZONE, and TZ keeps each row's offset.
- Use QUALIFY to filter on window results, for example `QUALIFY ROW_NUMBER() OVER (...) = 1` to dedupe. It
  runs after window functions and before DISTINCT and ORDER BY.
- Dedupe the MERGE source first. With ERROR_ON_NONDETERMINISTIC_MERGE at its default TRUE, multiple source
  rows matching one target row raise an error. FALSE picks an undefined row, so don't set it to hide duplicates.
- Reference every model and source with ref() or source(), never a hard-coded schema.table. This sets run
  order and lets the target schema change per environment.
- Give every incremental model a unique_key. Without one, most adapters append each run and create duplicates.
- Wrap incremental-only SQL in is_incremental(). It is false on the first build, with --full-refresh, and
  when the table does not exist.
- Run with --full-refresh after changing incremental logic, since a normal run only processes new rows.
- Set on_schema_change deliberately. The default `ignore` skips new columns and fails on removed ones.
  `sync_all_columns` adds and drops columns.
- Set `contract: enforced: true` only when every column has name and data_type. Views take no constraints,
  and ephemeral and Python models are unsupported.

Sources: postgresql.org/docs/16 (functions-subquery, functions-comparison, datatype-datetime, functions-datetime,
functions-math, datatype-character, sql-createtable, sql-insert, queries-with, sql-select, sql-createindex,
sql-altertype, sql-altertable); github.com/pressly/goose v3.30.2 README; postgis.net/docs/using_postgis_dbmanagement;
docs.snowflake.com (identifiers-syntax, data-types-datetime, constructs/qualify, sql/merge);
docs.getdbt.com (incremental-models, ref, model-contracts)
