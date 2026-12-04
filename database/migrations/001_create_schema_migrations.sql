-- SQLite reference migration. Apply exactly once, outside HTTP requests.
BEGIN IMMEDIATE;
CREATE TABLE schema_migrations (
    version INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    applied_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO schema_migrations (version, name)
VALUES (1, 'create_schema_migrations');
COMMIT;
