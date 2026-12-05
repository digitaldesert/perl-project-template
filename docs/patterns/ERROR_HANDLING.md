# Errors, logging and configuration

CORE. Expected domain errors are structured; unexpected I/O or DB failures
are exceptions. Catch at an explicit boundary, not every line. Do not send
raw `$@`, SQL, file paths, credentials or submitted data to browsers or logs.

Standalone `lib/App/Pattern/Boundary.pm` demonstrates an adapter around work
with an explicit result contract. In the actual starter use App->run and
App::Web->failure instead of introducing another HTTP exception layer.

```perl standalone
package App::Pattern::Boundary;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Execute trusted work, distinguishing a thrown exception from a false value.
# Return only a generic failure code to the caller; do not log input or $@.
sub execute ($work) {
    my $value;
    local $@;
    my $ok = eval {
        $value = $work->();
        1;
    };

    if (!$ok) {
        warn "Operation failed\n";
        return { ok => 0, code => 'internal_error' };
    }
    return { ok => 1, value => $value };
}

1;

__END__

=head1 NAME

App::Pattern::Boundary - illustrative exception boundary

=head1 CONTRACT

C<execute> accepts a trusted zero-argument callback. False and undef callback
results are successful values; a thrown exception returns internal_error.
The example deliberately logs only a fixed message.

=cut
```

In real infrastructure, capture `$@` immediately if required for safe handling;
logging must never overwrite the original exception before classification.
For private logs use allowlisted fields: event, trusted request correlation ID,
operation, safe error category and elapsed time when useful. Keep logging out
of CGI stdout. Do not expose a stack trace even if the environment says
'development' on a publicly accessible host. Static public 4xx/5xx pages must
remain usable without Perl, a DB, a renderer or a CDN.

Configuration: read once per request using the approved loader. Starter
`App::Config->load($root)` returns only a validated asset_mode from
`conf/app.json`. Use trusted project paths, fail closed on invalid required
values, and do not assume environment-specific config is implemented. Never
store real credentials in the tracked sample config. Optional settings need
explicit defaults; production-required secrets have no insecure fallback.

## Error boundaries and diagnostic state

Use a success sentinel in `eval BLOCK`, not `$@` truthiness or the callback's
return value. Localize `$@` when the boundary should preserve its caller's
exception state. If rethrowing or classifying, capture `$@` immediately after
`eval`, before cleanup, logging or any nested eval; thrown objects can overload
boolean/string behavior. Do not replace the primary failure with a secondary
cleanup failure; record both in sanitized diagnostics and quarantine uncertain
resources. Do not catch fatal errors simply to continue with partial writes.

Check each relevant builtin's documented success result (`open`, `read`,
`close`, `rename`, `system`); capture `$!` or `$?` promptly when needed. Do not
use `eval STRING` or interpolate secrets in `die`. `Carp` can help trusted
module diagnostics, but stack traces stay private. Warnings remain enabled;
fix the cause rather than suppressing general warning categories.
A CGI error before headers can become a safe 500; after headers/streaming begin,
log the error and terminate safely, never print a second header block.

**Verify:** thrown errors, false/undef success, missing/corrupt config, failure
while generating a fallback, sanitized output, and exactly one CGI header block.

## Reading and authority

[PBP] chapters 10 and 13; [MASTER] debugging and exception-related topics; [MP] Functions. Runtime: [eval](https://perldoc.perl.org/5.26.3/functions/eval), [perlvar](https://perldoc.perl.org/5.26.3/perlvar). See [REFERENCES](REFERENCES.md) for editions, scope and source links.
