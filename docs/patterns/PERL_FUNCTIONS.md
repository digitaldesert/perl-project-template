# Perl functions and control flow

CORE. Applies to new and substantively changed first-party Perl. Binding sources:
root CODING_STANDARDS.md and docs/PERL_PERFORMANCE.md. Use the exact .perltidyrc.

## Canonical function module

Standalone module: `lib/App/Pattern/Function.pm` (illustrative namespace; don't
add it to an application unless needed). Positional signatures, explicit
returns, no implicit `@_`, lexical variables, one responsibility per function.

```perl standalone
package App::Pattern::Function;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Return the first matching record or undef without copying the collection.
sub first_by_id ($records, $wanted_id) {
    for my $record (@{$records}) {
        return $record if $record->{id} eq $wanted_id;
    }
    return undef;
}

# Default missing input without discarding a legitimate zero.
sub page_offset ($offset = undef) {
    return $offset // 0;
}

# Build a membership index for repeated exact lookups of validated identifiers.
sub index_ids ($ids) {
    my %index;
    for my $id (@{$ids}) {
        $index{$id} = 1;
    }
    return \%index;
}

1;

__END__

=head1 NAME

App::Pattern::Function - illustrative pure Perl functions

=head1 CONTRACT

C<first_by_id> accepts validated records and IDs and returns a borrowed record
reference or undef. C<page_offset> accepts a validated offset or undef.
C<index_ids> returns a new membership hash reference, not an ordered list.
None of these functions mutates its input.

=cut
```

## Choose one explicit contract

| Situation | Preferred form |
| --- | --- |
| Missing vs zero or empty | `defined`, `//` |
| Hash key presence | `exists $record->{key}` |
| Boolean test | explicit boolean contract; `if ($enabled)` |
| Exact text | `eq`, `ne` |
| Validated numeric values | `==`, `<`, `>=` |
| Literal substring | `index($text, $needle) >= 0` |
| Entire input validation | `\A` and `\z` anchors |
| One match | `for` and early return |
| Every match | `grep` or a straightforward loop |
| Large data | references, bounded batches, incremental processing |

Defaults in signatures apply to omitted arguments, not explicit undef. Use a
trailing `%args` for constructor options or `@items` only for true variadic
interfaces. Never use later named signature syntax. Do not change arity or
aliasing semantics when converting legacy functions. Prefer explicit `return
undef` for absent scalar results, `return []` only for a documented empty
collection contract, and bare `return` for void. Do not interchange these.

Callbacks must match their invoker's exact argument contract. Example fragment:

```perl
# Test membership for an invoker that supplies exactly one record.
my $predicate = sub ($record) {
    return exists $record->{id};
};
```

Use four spaces, separate else/elsif, one statement per line, meaningful
comments immediately before each sub or callback. Never suppress warnings
except the approved experimental signatures category. No smartmatch,
string eval, implicit forwarding, post-5.26 syntax or package mutable state.

## Context, aliasing and call contracts

- Use a scalar/reference return for public APIs unless list semantics are
  explicitly required. `return undef` in list context returns one undefined
  element, not an empty list. Test promised contexts; do not introduce
  `wantarray` merely to make an API clever.
- `for my $item (@items)` aliases the elements; changing `$item` changes the
  collection. `map` and `grep` alias `$_` as well. Treat them as read-only
  transformations; prefer an explicit loop for intentional mutation.
- Signature scalar parameters are lexical copies of scalar values, not aliases
  to caller scalars; a copied reference still points to the same referent.
  Review callers when converting `@_`-based code, especially mutators and
  prototypes. Avoid signatures on special callbacks with a different protocol
  (e.g. ordinary `sort` comparators use `$a` and `$b`).
- Prefer `map` to transform every element and `grep` to select all matching
  elements. Never claim a loop always wins. For existence or first-match
  queries stop early; do not allocate the complete filtered list.
- Avoid chained `map`/`grep` only where they obscure intent or materialize large
  intermediate lists. Choose meaningful names and explicit parentheses where
  list operators or precedence could mislead.
- Distinguish `my $n = @items` (count) from `my ($n) = @items` (first item).
  Do not use hash iteration order as a public contract. Never use `$1` after
  an unchecked match; copy captures from a successful match promptly.

For input-driven collections, see PERL_DATA_STRUCTURES and PERL_REGEX.
Do not substitute `||` for `//` without a documented false-value policy.

**Verify:** missing/undef/zero/empty input, no-match and first-match behavior,
return type, nonmutation, callback arity, warnings and target interpreter.

## Reading and authority

[MP] Functions and language; [LP] scalar/list contexts, control flow and subroutines; [PBP] chapters 4–9 and 11. Runtime: [perlsub](https://perldoc.perl.org/5.26.3/perlsub), [perlop](https://perldoc.perl.org/5.26.3/perlop), [perlsyn](https://perldoc.perl.org/5.26.3/perlsyn). See [REFERENCES](REFERENCES.md) for editions, scope and source links.
