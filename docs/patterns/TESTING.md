# Testing and quality gates

MIXED. Use the existing Test::More suite and `perl script/verify.pl`. Test
actual behavior and caller contracts rather than only source-text matches.
Test the target Perl 5.26.3 interpreter if available; newer Perl is not proof
of minimum-version compatibility.

Standalone illustrative `t/patterns.t`, using the example modules from
PERL_FUNCTIONS, PERL_OBJECTS, INPUT_VALIDATION, SERVICES, PERL_DATA_STRUCTURES,
PERL_REGEX, FILES_AND_ENCODING and ERROR_HANDLING. Extract these
modules only to an isolated example tree; they are not installed in v3.

```perl standalone
use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use Test::More;
use App::Pattern::Function;
use App::Pattern::Counter;
use App::Pattern::Validation;
use App::Pattern::Total;
use App::Pattern::Collection;
use App::Pattern::Text;
use App::Pattern::Files;
use App::Pattern::Boundary;
use File::Temp qw(tempdir);

my $records = [{ id => '01' }, { id => '02' }];
is(App::Pattern::Function::first_by_id($records, '02'), $records->[1],
    'returns original matching record');
is(App::Pattern::Function::first_by_id($records, '03'), undef, 'no match');
is(App::Pattern::Function::page_offset(), 0, 'omitted offset defaults');
is(App::Pattern::Function::page_offset(0), 0, 'zero preserved');
is_deeply(App::Pattern::Function::index_ids(['01', '02', '01']),
    { '01' => 1, '02' => 1 }, 'deduplicated membership index');

my $first = App::Pattern::Counter->new(count => 1);
my $second = App::Pattern::Counter->new();
is($first->increment(), 2, 'increment returns new count');
is($second->count(), 0, 'instances are isolated');
my $ok = eval {
    App::Pattern::Counter->new(count => -1);
    1;
};
ok(!$ok, 'invalid constructor input rejected');

is(App::Pattern::Validation::positive_id('12'), 12, 'valid numeric ID');
is(App::Pattern::Validation::positive_id('0'), undef, 'zero is not an ID');
is(App::Pattern::Validation::positive_id([]), undef, 'reference rejected');
is(App::Pattern::Validation::ascii_slug(' A__B '), 'a-b', 'ASCII normalization');
is(App::Pattern::Validation::ascii_slug("caf\x{e9}"), undef, 'ASCII policy explicit');
is(App::Pattern::Validation::title(" caf\x{e9} "), "caf\x{e9}", 'Unicode title preserved');
is(App::Pattern::Validation::title("bad\nline"), undef, 'control rejected');
is_deeply(App::Pattern::Total::calculate(2, 125), { ok => 1, total_cents => 250 },
    'exact integer result');
is_deeply(App::Pattern::Total::calculate(0, 125), { ok => 1, total_cents => 0 },
    'zero quantity preserved');
is_deeply(App::Pattern::Total::calculate(-1, 125), { ok => 0, code => 'invalid_amount' },
    'invalid amount rejected');

# Verify constructor argument and mutation contracts, including false values.
for my $options ([count => undef], [count => 1, count => 2], ['count'], [other => 1]) {
    my $accepted = eval {
        App::Pattern::Counter->new(@{$options});
        1;
    };
    ok(!$accepted, 'invalid constructor option contract rejected');
}
my $max = App::Pattern::Counter->new(count => 999999);
my $advanced = eval { $max->increment(); 1 };
ok(!$advanced, 'counter overflow rejected');
is($max->count(), 999999, 'failed increment leaves state unchanged');
is(App::Pattern::Function::page_offset(undef), 0, 'explicit undef defaults by contract');
is(App::Pattern::Function::first_by_id([], '01'), undef, 'empty collection');
is(App::Pattern::Validation::title("one\x{2028}two"), undef, 'Unicode line separator rejected');
is(App::Pattern::Validation::title("one\x{2029}two"), undef, 'Unicode paragraph separator rejected');
is(App::Pattern::Validation::positive_id('01'), undef, 'leading zero rejected');
is(App::Pattern::Validation::positive_id('999999999'), 999999999, 'ID upper bound');
is(App::Pattern::Validation::positive_id('1000000000'), undef, 'ID outside range');
is_deeply(App::Pattern::Total::calculate(9999, 99999),
    { ok => 1, total_cents => 999890001 }, 'maximum valid calculation');

my $rankable = [{ id => '02', score => 5 }, { id => '01', score => 5 },
    { id => '03', score => 9 }];
is_deeply(App::Pattern::Collection::unique_ids(['0', '01', '0']), ['0', '01'],
    'stable exact deduplication');
is_deeply(App::Pattern::Collection::unique_ids([]), [], 'empty deduplication');
is(App::Pattern::Collection::by_id($rankable)->{'02'}, $rankable->[0],
    'index borrows original record');
my $indexed = eval { App::Pattern::Collection::by_id([$rankable->[0], $rankable->[0]]); 1 };
ok(!$indexed, 'duplicate ID rejected');
is_deeply([map { $_->{id} } @{App::Pattern::Collection::ranked($rankable)}],
    ['03', '01', '02'], 'numeric order with deterministic ties');
is_deeply([map { $_->{id} } @{$rankable}], ['02', '01', '03'], 'sort leaves input order');
is_deeply(App::Pattern::Text::product_code('AB-001'),
    { prefix => 'AB', serial => '001' }, 'preserves string serial');
is(App::Pattern::Text::product_code("AB-001\n"), undef, 'no trailing newline');
is(App::Pattern::Text::product_code("AB-\x{0661}"), undef, 'reject Unicode digit');
is(App::Pattern::Text::product_code('ABCD-1234567')->{serial}, '1234567', 'maximum code');
is(App::Pattern::Text::contains('a.b', '.'), 1, 'literal metacharacter');
is(App::Pattern::Text::contains('abc', '.'), 0, 'not a wildcard');
is(App::Pattern::Text::contains('abc', ''), 1, 'empty literal contract');
is_deeply(App::Pattern::Boundary::execute(sub () { return 0; }),
    { ok => 1, value => 0 }, 'false callback is success');
is_deeply(App::Pattern::Boundary::execute(sub () { return undef; }),
    { ok => 1, value => undef }, 'undef callback is success');
{
    my @warnings;
    local $SIG{__WARN__} = sub ($message) { push @warnings, $message; };
    is_deeply(App::Pattern::Boundary::execute(sub () { die 'private detail'; }),
        { ok => 0, code => 'internal_error' }, 'safe exception result');
    is_deeply(\@warnings, ["Operation failed\n"], 'safe fixed warning');
}
my $dir = tempdir(CLEANUP => 1);
my $path = "$dir/input.txt";
for my $case (['', ''], ["caf\xc3\xa9", "caf\x{e9}"], ['x' x 65536, 'x' x 65536]) {
    open my $fh, '>:raw', $path or die 'Cannot create fixture';
    print {$fh} $case->[0] or die 'Cannot write fixture';
    close $fh or die 'Cannot close fixture';
    is(App::Pattern::Files::read_text($path), $case->[1], 'valid bounded UTF-8 fixture');
}
for my $bytes ("\xff", 'x' x 65537) {
    open my $fh, '>:raw', $path or die 'Cannot create fixture';
    print {$fh} $bytes or die 'Cannot write fixture';
    close $fh or die 'Cannot close fixture';
    my $read = eval { App::Pattern::Files::read_text($path); 1 };
    ok(!$read, 'invalid UTF-8 or oversized fixture rejected');
}
my $missing = eval { App::Pattern::Files::read_text("$dir/missing"); 1 };
ok(!$missing, 'missing file rejected');

done_testing;
```

Use focused tests first, then the full suite. Name tests for observed behavior;
use synthetic input, isolate time/environment and temporary directories. When
fixing a bug, demonstrate a failing regression before the correction where
practical. Do not weaken existing tests to make the new code pass.

## Test layers

| Layer | Verify |
| --- | --- |
| Pure Perl | normal/boundary/invalid values, exact returns, no mutation |
| Objects | initialization, independence, dependency contracts |
| Store (optional) | disposable real DB, owner scope, constraints, rollback |
| Dispatch | actual request/response hashes, full page vs fragment, errors |
| CGI | fresh subprocess, raw headers, HEAD, startup errors |
| HTTP server | real rewrites, CGI handlers, path info, TLS, status, private boundaries |
| Browser | real CDN/CSP, accessibility, HTMX, no-JS behavior |
| Conventions | preamble, comments, package path, approved dependency, formatter |

Reuse `t/01-web.t`, `t/04-cgi.t`, and `t/05-conventions.t` as existing examples.
For dynamic features add actual parser, renderer and negative security tests.
Do not claim a mock, regex or direct dispatch test proves HTTP integration.

## Commands from project root

```sh
perl -v
perl script/verify.pl
prove -Ilib -lr t
perltidy --version
perltidy -pro=.perltidyrc -st lib/App/Web.pm | diff -u lib/App/Web.pm -
```

Use the exact tracked profile and explicit first-party files only. `perl -c`
executes compile-time code; inspect first. Missing tooling is a reported
limitation, not a passing check. Use the actual target interpreter and its
matching dependencies when available. Record the commands, versions, test
counts and failures. Perl::Critic is advisory unless the project defines
specific mandatory policies; do not change signatures or disable warnings to
appease generic diagnostics. Never use production databases or credentials.

## Regression design and compatibility evidence

Use table-driven cases for missing/undef/zero, invalid references, malformed
Unicode and maximum sizes. Verify reference identity when a borrowed reference
is promised and deep equality when independent value equality is promised.
Assert that inputs and state stay unchanged on failure. Test errors with a
success sentinel and capture diagnostics; check warnings without turning every
warning globally fatal in production. Avoid overfitting to exact error text.
For deterministic randomized tests retain seed and minimal failing fixture.
Assert properties such as ordering, membership, sum conservation, idempotency
and duplicate handling rather than only happy-path fixtures.

Run compile, tests and POD checks on isolated extracted examples as well as the
actual project. On the real target use its interpreter for `prove` (e.g.
`"$PERL" -S prove -Ilib -lr t`), verifying which interpreter the harness uses;
never rely on whatever `prove` happens to resolve to without checking.
Record target interpreter, architecture, module versions, SQLite engine and
exact formatting profile. Newer Perl can supplement but not replace target
execution. A dependency that happens to be installed locally is not proof that
it is core or available on shared hosting. See PERL_COMPATIBILITY.

## Reading and authority

[PBP] chapter 18; [MP] test-related topics; [MASTER] profiling test suites. Runtime: [Test::More](https://perldoc.perl.org/5.26.3/Test::More), [perlrun](https://perldoc.perl.org/5.26.3/perlrun). See [REFERENCES](REFERENCES.md) for editions, scope and source links.

For CGI-facing changes, test the cheap rejection path and prove no unnecessary service initialization or state mutation. See [CGI_SECURITY](CGI_SECURITY.md), [CGI_REQUEST_LIMITS](CGI_REQUEST_LIMITS.md) and [CGI_BENCHMARKING](CGI_BENCHMARKING.md). Isolated sample tests are not a substitute for exact target and real HTTP integration.
