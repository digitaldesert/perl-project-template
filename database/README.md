# Database directory

- migrations/: immutable numbered SQL changes. The first is a functioning
  SQLite migration ledger; apply only if you choose the SQLite reference.
- data/: ignored local runtime data, never web-accessible or committed.

See docs/DATABASE.md for the exact application command and future migration
contract. Nothing here is executed by CGI.
