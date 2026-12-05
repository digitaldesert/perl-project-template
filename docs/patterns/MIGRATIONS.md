# SQLite migrations

OPTIONAL. The v3 starter contains only migration 001, which creates and records
the schema ledger. There is no general migration runner. Use actual repository
tooling; never apply the example to a live or unrelated database.

Illustrative standalone migration for a future notes feature:
`database/migrations/002_create_notes.sql`. Requires version 001 and the
chosen ownership model. Here `owner_id` is a logical authenticated principal;
when a real users table exists, add its approved FK and deletion policy.
The example deliberately does not create or simulate a users table.

```sql standalone
-- Create owned notes. Requires 001_create_schema_migrations.
-- Run once on an isolated SQLite database with predecessor verified.
PRAGMA foreign_keys = ON;
BEGIN IMMEDIATE;

-- Stable IDs preserve note identity independently of title or slug changes.
CREATE TABLE notes (
    id INTEGER PRIMARY KEY,
    owner_id INTEGER NOT NULL CHECK (owner_id > 0),
    title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 120),
    slug TEXT NOT NULL CHECK (length(slug) BETWEEN 1 AND 80),
    version INTEGER NOT NULL DEFAULT 1 CHECK (version > 0),
    UNIQUE (owner_id, slug)
);

-- Record the migration only as part of the successful transaction.
INSERT INTO schema_migrations (version, name)
VALUES (2, 'create_notes');

COMMIT;
```

This is an example for a disposable database. The caller/runner must check
that version 001 is the exact predecessor, execute with stop-on-error, and
roll back on failure. BEGIN alone is not sufficient if a client continues
executing statements after errors. Use a single migration transaction owner;
do not nest BEGIN statements. Match actual SQLite version and driver behavior.
The table constraints complement rather than replace application validation.
The unique index already covers owner/slug lookup; do not add a redundant one.

Example verification for an adopted copy of this migration, from repository
root with sqlite3 available (do not run until the file has been created):

```sh
work=$(mktemp -d) || exit 1
trap 'rm -rf -- "$work"' EXIT
sqlite3 -bail "$work/test.sqlite" < database/migrations/001_create_schema_migrations.sql &&
sqlite3 -bail "$work/test.sqlite" < database/migrations/002_create_notes.sql &&
sqlite3 -bail "$work/test.sqlite" 'PRAGMA integrity_check; SELECT version, name FROM schema_migrations ORDER BY version;'
```

Inspect exit status, ledger, schema, data and integrity output. Test repeats,
wrong predecessor and a deliberately failing migration in independent disposable
copies. A real runner should validate applied order/checksums, serialize
concurrent migrations, record success atomically and expose nonzero failure.
Never execute migrations in CGI requests. Applied migrations are immutable
except explicitly authorized formatting with equivalence verification.

Use uppercase SQL keywords and types, snake_case identifiers, four spaces,
one column/constraint per line, separate statements by blank lines, comments
before each substantive DDL/data operation. No semicolons in comments when the
existing harness strips comments. Back up and rehearse restores before an
authorized rollout; never reset a live DB to fix a migration.

## Repeatable and safe schema evolution

SQLite uses dynamic typing unless a supported stricter schema is selected.
The illustrative notes table is not a complete database-level validator:
length, CHECK and affinity do not replace type/domain constraints. For a new
production schema evaluate `typeof` constraints or STRICT tables (SQLite
3.37.0+) with the actual engine. Do not silently rewrite an applied migration.
Confirm the ledger has exact expected versions, not merely MAX(version).
Validate schema invariants and foreign keys (`PRAGMA foreign_key_check` as well
as `integrity_check`), and verify foreign_keys is actually enabled. Inspect
any migration that changes an existing column, constraint or index; table
rebuilds must preserve dependent triggers, indexes, foreign keys and IDs.

Serialize migration work before checking the predecessor to avoid two runners
both passing a preflight check. The runner must own the lock/transaction design;
if it owns BEGIN/COMMIT, omit nested transaction statements in migrations.
Take a consistent SQLite backup (including live WAL considerations), not a
blind copy of the main database during writes. Exercise upgrade from supported
historical versions, failure mid-script and recovery from a verified backup.
Use the installed SQLite engine version, not the Perl or sqlite3 CLI version
as a proxy for the DBD::SQLite bundled engine.

## Reading and authority

[DBI-BOOK] database programming background; [DBI], [SQLITE-DRIVER], [SQLITE] for actual transaction, migration and constraint semantics. The numbered ledger and formatting are local project conventions. See [REFERENCES](REFERENCES.md) for editions, scope and source links.
