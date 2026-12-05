# Database stores, identity and atomic writes

OPTIONAL. No DBI or application database connection is shipped in v3. Adopt
only after approving DBI/DBD::SQLite (or the chosen existing driver), a private
connection policy, and the schema. Use framework-managed handles if present.
This example assumes SQLite, the notes table in MIGRATIONS.md, and an already
authenticated, authorized owner represented by a positive numeric ID.

Standalone `lib/App/Note/Store.pm` (requires an injected DBI-compatible handle;
no connection creation, transaction ownership or authentication in this class).

```perl standalone
package App::Note::Store;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Retain the approved request-local handle, not credentials or a new connection.
sub new ($class, %args) {
    die 'Unknown store option' if grep { $_ ne 'dbh' } keys %args;
    die 'Database handle required' unless $args{dbh};
    return bless { dbh => $args{dbh} }, $class;
}

# Return the owned note or undef; caller supplies validated IDs.
sub find_by_id ($self, $owner_id, $note_id) {
    return $self->{dbh}->selectrow_hashref(
        'SELECT id, title, slug, version FROM notes WHERE owner_id = ? AND id = ?',
        undef,
        $owner_id,
        $note_id,
    );
}

# Update one owned note in place only at the expected version.
# Caller validates title and slug, and handles conflicts and transaction scope.
sub update_title ($self, $owner_id, $note_id, $version, $title, $slug) {
    my $rows = $self->{dbh}->do(
        'UPDATE notes SET title = ?, slug = ?, version = version + 1 '
            . 'WHERE owner_id = ? AND id = ? AND version = ?',
        undef,
        $title,
        $slug,
        $owner_id,
        $note_id,
        $version,
    );
    die 'Database update failed' unless defined $rows;
    return 0 + $rows;
}

1;

__END__

=head1 NAME

App::Note::Store - illustrative owner-scoped database access

=head1 CONTRACT

The injected handle has RaiseError enabled and PrintError disabled. The caller
owns transaction lifecycle and resolves authorization. C<find_by_id> returns a
hash reference or undef. C<update_title> returns 1 for a successful update,
0 for no matching owned version (including stale or inaccessible records).
Unique-constraint and infrastructure failures propagate; the service classifies
these without exposing SQL or cross-owner existence.

=cut
```

The DBI handle must be configured with `RaiseError => 1, PrintError => 0`
(the first means exceptions enabled); enable and verify SQLite foreign keys
per connection before starting transactions; verify driver Unicode settings.
Do not use `$rows` truthiness to check changed rows: DBI may return `0E0`.
For this PK-scoped UPDATE exactly one row is success. Zero does not establish
whether a different owner has that record. Resolve 404/409 only using an
owner-scoped query and the existing response policy.

## Transaction owner

Use the existing framework transaction manager where available. The following
is a contract for a request-local, verified DBI driver, not a universal copyable
helper. A manager must own the connection, rollback and quarantine decisions.

```text
require usable handle, RaiseError and no existing caller transaction
begin transaction and confirm success
run trusted work; commit only if the domain result permits it
if work fails: preserve original error; attempt rollback
if begin or commit fails: preserve original error; assess driver state
  roll back if appropriate; invalidate handle if state cannot be established
if rollback fails: quarantine handle, prevent further use, report both failures
return result only after confirmed commit
```

Do not infer physical SQLite transaction state from DBI AutoCommit alone.
A failed SQLite COMMIT due to SQLITE_BUSY may leave the transaction active;
other errors can roll back automatically. Confirm the installed driver's state
API and behavior (for example `sqlite_get_autocommit` if supported) before
returning a handle to use. When the state is uncertain, discard/quarantine it
through the owning manager and prevent reuse; merely dying is not quarantine.
Never set AutoCommit back to true as a cleanup shortcut because that can commit.
Do not blindly retry a complete write after a failed commit or ambiguous
outcome. Retry only the operation allowed by the verified driver and business
idempotency policy, with a bounded budget. Capture driver diagnostics before
another DBI call overwrites them. Expected domain error hashes do not throw;
ensure no commit occurs if they indicate abort. The caller must not emit success
until commit is confirmed. Preserve primary and cleanup failures privately.

## Identity and persistence rules

| Evidence | Required behavior |
| --- | --- |
| Valid existing owned ID | Update that canonical row when explicitly requested |
| Exact scoped identity key | Resolve to existing ID if the domain permits |
| No matching key | Create only after validation and uniqueness enforcement |
| Keys disagree or normalization collides | Explicit conflict; no automatic merge |
| Same product, new purchase/event | Keep a separate historical transaction |
| Same source event/confirmation | Reject or idempotently return prior result per contract |

Names are display values. Slugs are optional business identity keys, not
foreign keys. Define scope, variants and normalization together with constraints.
Do not use INSERT OR REPLACE on referenced canonical rows. Preserve IDs and
historical snapshots. Prepare repeated statements once, use bound values,
select required columns, and avoid N+1 queries. Only allowlisted identifier
choices may be interpolated; bind placeholders cannot stand for identifiers.

## Query shape and concurrent identity resolution

Use one request-local connection per needed database, not a process-global
cache or a new handle per store. Start write transactions late and end them
promptly; avoid network work or rendering while holding a write lock. Configure
bounded busy handling per approved driver. WAL can improve reader/writer
concurrency but still permits only one SQLite writer at a time; verify host
filesystem and permissions. Do not impose an application FIFO or pool solely
for theoretical speed in native CGI.

An application SELECT followed by INSERT is not a uniqueness guarantee under
concurrency. Use scoped unique constraints and either an approved version-
compatible UPSERT or conflict handling and a scoped re-read. SQLite UPSERT
requires SQLite 3.24.0+; RETURNING requires 3.35.0+ independently of Perl version.
Do not treat all constraint violations as duplicate identity; classify actual
errors and preserve historical rows. Test the same logical operation on two
independent connections. Avoid `SELECT *`, unbounded `fetchall_arrayref`,
queries inside record loops and unnecessary indexes. Prefer keyset pagination
where appropriate; define stable ordering and a unique tie breaker. Use
EXPLAIN QUERY PLAN with representative cardinalities before index changes.

**Verify:** cross-owner read/write, missing record, stale version, duplicate
slug, actual unique constraints, rollback, transaction ownership, and concurrent
writes on disposable databases. Do not assume mock handles prove DB behavior.

## Reading and authority

[PBP] interfaces and error handling; [DBI-BOOK] database programming as further reading; [DBI], [SQLITE-DRIVER], [SQLITE] are authoritative for runtime behavior. [PC] database recipes are historical and must not override modern SQL/security rules. See [REFERENCES](REFERENCES.md) for editions, scope and source links.
