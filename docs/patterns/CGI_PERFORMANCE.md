# Fresh-process CGI performance patterns

CORE. The binding Level 1 and conditional Level 2 rules are in
`docs/PERL_PERFORMANCE.md`. This document illustrates their application, not a
new performance policy. Correctness, security, host portability and the
existing framework contract come first.

## Repeated lookup vs one-off lookup

For a single search, use early exit as in PERL_FUNCTIONS. For many repeated
lookups against the same validated collection, build a hash once. Illustrative
fragment inside a function, assuming unique record IDs:

```perl
my %by_id;
for my $record (@{$records}) {
    die 'Duplicate record ID' if exists $by_id{ $record->{id} };
    $by_id{ $record->{id} } = $record;
}
for my $id (@{$requested_ids}) {
    next unless exists $by_id{$id};
    # Process this matching record in the requested order.
    my $record = $by_id{$id};
    $process->($record);
}
```

Do not index every one-off lookup or discard duplicates by accident. Keep
invariant calculations outside loops; preserve changing values and side
effects. Use a simple one-pass loop when it avoids unnecessary allocations;
map/grep remain idiomatic where clear and appropriate. Reuse a prepared SQL
statement/connection; replace avoidable N+1 queries with equivalent joins or
bounded batches. Stream large inputs through correct parsers.

## Load dependencies deliberately

For the existing core-only starter, avoid adding modules merely for a small
loop or comparison. Core modules can be XS-backed; pure Perl has compilation
costs too. Use explicit imports; `use Module ();` where no exports are needed.
For an authorized optional module, deferred `require` may help only where it
preserves compile-time registration, prototypes, dispatch and error handling.
Do not dynamically require a module name from request data. Confirm actual
interpreter, versions, ABI, native libraries and shared-host availability.
Never replace approved security primitives with homemade code to save startup.

## Measure the whole request

Compare the same request, same environment, same interpreter and equivalent
responses using repeated fresh processes. A simple local timing approach
(where `/usr/bin/time -p` is available) is:

```sh
REQUEST_METHOD=GET PATH_INFO=/status HTTP_HX_REQUEST=true \
    /usr/bin/time -p perl public/index.cgi > /dev/null
```

Repeat for baseline and candidate, small/normal/large workloads as appropriate;
retain response checks separately, record median wall time and CPU, memory
where supported and limitations. This invocation bypasses Apache: it does not
measure HTTP transport or rewrite costs. Do not use an already-loaded
microbenchmark to justify a CGI dependency. No speculative Level 3 tuning,
new persistent infrastructure or unmeasured speed claims.

## Optimization decision table

| Candidate | Default decision |
| --- | --- |
| Nested repeated lookup | Consider a hash index; expected O(n + m) vs O(n × m), extra O(n) storage |
| First match only | Early exit; no extra result collection |
| Repeated expensive sort key | Compute key once per item if measured useful |
| `map` vs `for`, method vs function | Choose clarity; benchmark only meaningful hotspots |
| Large result set | Stream or bounded batches; preserve order and failure contract |
| XS vs pure Perl | Compare full startup + work, ABI/host availability and transitive dependencies |
| Deferred module loading | Only optional rarely used paths, verified compile/runtime behavior |
| SQL N+1 | Reduce round trips and rows; verify semantics and query plan |

## Reproducible comparison

Measure actual CGI startup, configuration, imports, DB/renderer work and output,
not just a warm loop. Use the same exact interpreter, environment, fixtures and
request headers/body. Compare a cheap route and a representative heavy route;
include failure paths and memory limits. Alternate baseline and candidate to
reduce drift; collect at least 20 independent processes per case (more for
stable tail estimates). Retain median, p95, CPU, memory if available, sample
size and variation, including first-run versus warmed OS caches. Check raw
status/headers and normalized bodies separately; exclude only documented
nondeterministic fields. `/usr/bin/time -p` precision may be too coarse for
short requests: use an external high-resolution harness when available.

`Benchmark`/NYTProf and DBI profiling are useful development diagnostics, not
production dependencies or end-to-end proof. XS may save much more runtime
than it adds in startup, and pure Perl may cost more to compile; neither wins
by category. Do not claim a measured improvement unless the data supports it.
The Level 3 manual tuning prohibition remains unchanged.

**Verify:** equivalent outputs, valid edge cases, same authorization and
transactions, measured benefit, dependency/host compatibility and bounded
memory. Retain simple baseline if a proposed optimization lacks evidence.

## Reading and authority

[MASTER] chapters 4–5 (profiling and benchmarking); [MP] Style and Efficiency; [ALG] sorting and searching; [PC] hashes. Runtime: [perlperf](https://perldoc.perl.org/5.26.3/perlperf), [Benchmark](https://perldoc.perl.org/5.26.3/Benchmark). The fresh-process measurement protocol is a project adaptation. See [REFERENCES](REFERENCES.md) for editions, scope and source links.

Before selecting optimizations, apply [CGI_FIRST](CGI_FIRST.md) and [CGI_SECURITY](CGI_SECURITY.md). See [CGI_BENCHMARKING](CGI_BENCHMARKING.md) for expanded protocol and [CGI_RESOURCE_BUDGETS](CGI_RESOURCE_BUDGETS.md) for proposed ceilings. Cheap rejection is a performance requirement as well as a security requirement.
