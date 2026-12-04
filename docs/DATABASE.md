# Database architecture, identity and migrations

The starter has no live database dependency. It contains a working SQLite
reference ledger migration, not a product data model. A derived project
selects its SQL dialect, driver, schema ownership, migration process and
record lifecycle. Never apply this SQLite sample to MySQL/MariaDB/PostgreSQL.

## Optional SQLite reference installation

Use a disposable local database and the installed sqlite3 CLI from the repo root:

```sh
mkdir -p database/data
sqlite3 -bail database/data/app.sqlite < database/migrations/001_create_schema_migrations.sql
sqlite3 database/data/app.sqlite 'SELECT version, name, applied_at FROM schema_migrations ORDER BY version;'
```

Expect one row, version 1, create_schema_migrations. The migration creates and
records the ledger atomically; repeat execution intentionally fails without a
new ledger row. The ignored database/data directory is outside DocumentRoot.
No generic migration runner or runtime database connection is shipped.

## Entity identity and persistence

- Stable numeric IDs are primary/foreign keys and joins; names are display
  data, not reliable unique keys. Define the domain's canonical ownership,
  entity kind and meaningful variants/units before deciding uniqueness.
- When canonical entity matching is needed, centralize normalized slugs and
  external identities in one application-owned Identity/Resolver service.
  Preserve meaningful size, quantity, variant and use distinctions. Use
  deliberate Unicode normalization and deterministic collision behavior; do
  not indiscriminately strip semantics, merge similar names or use slugs as
  foreign keys. Do not add slugs to every table without a concrete need.
- Resolve by valid owner-scoped ID and approved exact external keys
  (barcode, supplier code, source reference, scoped slug where applicable).
  Match against the actual uniqueness/ownership constraints; detect evidence
  that disagrees or maps ambiguously and require deliberate resolution.
  Establish database unique constraints/partial indexes for the chosen domain.
- Update canonical rows in place with stable IDs, relationships and user
  details. Keep per-event/transaction historical snapshots immutable where
  required. A repeated product purchase can be legitimate; deduplicate the
  actual source event/invoice identity and confirmation token, not every
  matching item. Avoid INSERT OR REPLACE on rows with references: its deletion
  semantics may break identity/relationships. Use supported conflict/update
  logic and transactional concurrency controls.
- Prefer a simple practical relational model; each table/column/index must
  have a domain or integrity purpose. Scope every tenant-sensitive query
  to the authenticated identity resolved on the server. Do not assume
  shared organization data, roles, history retention or business rules.
- Preserve approved optimistic version checks, soft archive, audit/history
  retention and snapshots. Surface stale writes; never silently clobber
  records. Calculate money/units/rounding using the domain's authoritative
  representation and pure calculator; no conflicting JS/SQL formulas.

## DBI / SQLite and performance

Reuse the approved request-local connection (framework-managed when present).
Do not bypass its configuration or open unnecessary additional databases.
Where application owns DBI, use RaiseError => 1, PrintError => 0, appropriate
driver Unicode settings and explicit transaction ownership. Bind values,
allowlist dynamic identifiers, select required columns, prepare repeated
statements once, avoid N+1 queries, keep transactions short and atomic.
Add foreign-key enforcement and integrity constraints appropriate to driver.
Test SQLite foreign keys/durability; do not alter journal mode, busy timeouts
or other host-sensitive settings without filesystem/concurrency evidence.
Use query plans such as SQLite EXPLAIN QUERY PLAN for indexes and large
queries; compare representative fresh-process measurements when claiming a
speedup. See docs/PERL_PERFORMANCE.md. Include negative authorization,
concurrent/stale writes, duplicate/ambiguity resolution and atomic rollback
tests in disposable DBs. Never use customer data as tests.

## Migration contract

- Use immutable monotonic 001_description.sql, 002_description.sql, etc.;
  document purpose and predecessor. Each applied version recorded only on
  successful change. Use transactions where engine supports transactional
  DDL; document nontransactional recovery and concurrency/locking.
- Format manually: uppercase SQL keywords/types, snake_case identifiers,
  four spaces, one table column/constraint per line, trailing commas and
  blank lines between statements. Separate CREATE INDEX / ON / partial WHERE
  and ALTER TABLE / ADD COLUMN. Leading -- comments document predecessor;
  before substantive CREATE/INDEX/ALTER/update/rebuild explain purpose,
  ownership, integrity, retention and rollback considerations. Comments own
  lines with no semicolons if harness strips them. See CODING_STANDARDS.md.
- Normally never edit applied SQL. Formatting-only change requires explicit
  request, checksum review and before/after schema/data equivalence in
  disposable databases (including correct predecessor and preserved order,
  literals, constraints/columns and data). Report inaccessible host metadata.
  New schema/data behavior always gets a new migration.
- Back up the actual live DB before an authorized release; rehearse backup
  restore and migration on an isolated disposable copy. Test fresh install,
  upgrade from predecessor, data integrity, duplicate migration prevention,
  failure and rollback. Never drop/reset production data for formatting.
- Keep credentials, DB files, sidecars, backups and data out of Git/public/.
  Use least privilege. Never run schema changes in HTTP requests in this
  starter; if a project explicitly has a reviewed migration mechanism,
  do not silently alter that contract. Add a private script/ maintenance
  runner when the chosen database/lifecycle is defined. Inspect actual
  tooling; don't invent a command or claim live migration passed.
