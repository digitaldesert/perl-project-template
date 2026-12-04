# Database approach

The starter has no runtime database requirement. It includes a small,
working SQLite schema migration as a model of immutable numbered changes.
The final application may instead use MySQL/MariaDB or PostgreSQL; choose
a dialect explicitly and do not apply the SQLite sample to another DB.

## SQLite reference installation (optional)

Install the sqlite3 command-line client on your development machine if
you want to exercise the migration. From the repository root:

```sh
mkdir -p database/data
sqlite3 -bail database/data/app.sqlite < database/migrations/001_create_schema_migrations.sql
sqlite3 database/data/app.sqlite 'SELECT version, name, applied_at FROM schema_migrations ORDER BY version;'
```

Expect one row with version 1 and name create_schema_migrations. The file
creates the migration ledger and records its own version in one transaction.
Run it exactly once on a new database. A repeated execution intentionally
fails (it must not silently reapply a version). Take a backup before applying
further migrations. database/data is ignored and outside DocumentRoot.

## Project conventions

- Use 001_description.sql, 002_description.sql, etc. with monotonic
  numbers, predictable names, clear schema ownership. Add a new migration
  rather than editing one that has already been applied.
- Each migration records its version only on success; use a transaction
  where supported, noting any engine-specific DDL auto-commit behavior.
  If adopting a migration tool, its ledger replaces the sample ledger
  only through a documented decision.
- Test fresh installation and upgrade from supported prior release; capture
  backup/restore and recovery for destructive changes. Do not blindly
  retry partial DDL on engines without transactional schema changes.
- Use approved DBI/driver versions compatible with Perl 5.26.3. Keep DB
  handles per request, set appropriate RaiseError/transaction/error policy,
  and never build SQL from untrusted string concatenation. Bind data values,
  allowlist identifiers, close or clean up resources at the boundary.
- Never perform schema migration automatically inside an HTTP request.
  Use an explicit signed-off maintenance/deployment process. Do not
  silently connect to a live database for tests.
- Use fake fixtures, test databases isolated per run, and least-privilege
  accounts. Keep databases, credentials and backups outside DocumentRoot.

For new projects, add a scripts/ maintenance runner when the selected DB
and schema lifecycle are defined, covering locking/checksums or equivalent
once-only protection. This seed intentionally does not ship a generic
multi-dialect migration engine.
