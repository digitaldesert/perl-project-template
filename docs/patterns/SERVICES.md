# Services and pure domain calculations

CORE. Keep calculations independent of HTTP, templates, database and environment.
A small application need not create a service per trivial operation. Introduce
one when the domain rule is shared, nontrivial or independently testable.

Standalone `lib/App/Pattern/Total.pm`. The example uses integer counts and
integer cents with explicit bounds so calculations fit signed 32-bit integers.
It is not a general accounting or pricing engine.

```perl standalone
package App::Pattern::Total;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Calculate the line total from validated bounded non-negative integers.
# Return a structured expected error for invalid domain input.
sub calculate ($quantity, $unit_cents) {
    if (!defined $quantity || ref $quantity || $quantity !~ /\A[0-9]{1,4}\z/
        || !defined $unit_cents || ref $unit_cents || $unit_cents !~ /\A[0-9]{1,5}\z/) {
        return { ok => 0, code => 'invalid_amount' };
    }

    return {
        ok          => 1,
        total_cents => $quantity * $unit_cents,
    };
}

1;

__END__

=head1 NAME

App::Pattern::Total - pure bounded integer calculation example

=head1 CONTRACT

C<calculate> returns a new result hash with ok and either total_cents or a
stable error code. Inputs are integer strings/numbers in the specified bounds.
No persistence, I/O, formatting, rounding or side effects occur.

=cut
```

Use a consistent result contract within the project. Validation/domain failures
are expected and structured; unexpected infrastructure failures throw. Do not
mix `undef`, `0`, exceptions and error hashes for the same failure condition.
Keep HTTP status mapping at the controller, formatting at the view and SQL at
the store. Inject an explicit clock or configuration when deterministic rules
require them. Keep money and quantities in documented units; never introduce
floating point for exact currency arithmetic without an approved policy.

For a write operation: parse -> validate -> authorize -> calculate -> perform
related writes atomically -> choose response. Transaction ownership belongs to
one service or caller; stores must not commit a caller-owned transaction.
Avoid repeated lookups, redundant copies and separate JS reimplementations of
server business rules. Return only fields the next layer needs.

## Exact arithmetic and side effects

Define the units, maximum intermediate magnitude and rounding rule before
writing a calculation. The example maximum is 9999 × 99999 = 999890001,
within signed 32-bit range; a sum of many such lines may not fit. Check
accumulators and intermediate products separately. `use integer` is not an
overflow check or a money policy. If arbitrary precision is necessary, evaluate
an approved module with the actual target runtime and dependency cost.
For division or allocation, specify remainder ownership and deterministic ties;
assert that allocated integer amounts sum exactly to the original amount.

Do not hide I/O in a function named `calculate` or re-read configuration per
record. Return explicit domain results; an expected error result inside a
transaction does not trigger rollback automatically. The transaction owner
must decide before commit whether the entire unit succeeded. Keep externally
visible effects (email, network calls) outside retryable transaction callbacks;
use an approved durable outbox if reliable cross-system delivery is required.
Avoid memoization unless inputs, lifetime, memory bounds and invalidation are
explicit. In CGI, in-memory caches normally vanish after the request.

**Verify:** success, boundary values, invalid input, zero handling, exact units,
no side effects, repeatability and agreement between every calling workflow.

## Reading and authority

[PBP] chapters 9, 13 and 17; [MP] Functions and Style and Efficiency; [ALG] numerical and algorithmic techniques as further reading. Runtime: [perlnumber](https://perldoc.perl.org/5.26.3/perlnumber). See [REFERENCES](REFERENCES.md) for editions, scope and source links.
