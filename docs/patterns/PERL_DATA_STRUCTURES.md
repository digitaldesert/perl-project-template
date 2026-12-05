# Data structures, lookup, grouping and sorting

CORE. Select the data structure according to access patterns, not a preferred
Perl idiom. Complexity estimates assume bounded scalar keys and ordinary hash
behavior; they are not measured CGI latency claims.

| Need | Approach | Typical work |
| --- | --- | --- |
| One search in unsorted records | Early-exit loop | O(n) worst case, O(1) extra space |
| Many exact searches | Build hash once; probe repeatedly | Expected O(n + m), O(n) extra space |
| Preserve first-seen order with uniqueness | Hash plus output array | Expected O(n), O(n) extra space |
| Group records | Hash of arrays | Expected O(n), O(n) extra space |
| Sorted output | Built-in sort with deterministic comparator | O(n log n) typical |
| Only count or total | Single bounded traversal | O(n), O(1) extra space |
| Large persistent dataset | Indexed query, pagination or streaming | Depends on engine and plan |

Standalone `lib/App/Pattern/Collection.pm`. Validated inputs: ordinary arrays
of defined string IDs or record hashes containing a unique string `id` and a
bounded integer `score`. Result containers are new; record references are
borrowed. No input mutation. No new dependencies.

```perl standalone
package App::Pattern::Collection;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Keep the first occurrence of each exact ID, preserving input order.
sub unique_ids ($ids) {
    my %seen;
    my @unique;
    for my $id (@{$ids}) {
        next if exists $seen{$id};
        $seen{$id} = 1;
        push @unique, $id;
    }
    return \@unique;
}

# Build an index, rejecting duplicate record IDs rather than hiding collisions.
sub by_id ($records) {
    my %index;
    for my $record (@{$records}) {
        my $id = $record->{id};
        die 'Duplicate record ID' if exists $index{$id};
        $index{$id} = $record;
    }
    return \%index;
}

# Return descending numeric score, breaking ties by ascending exact string ID.
sub ranked ($records) {
    my @ranked = sort {
        $b->{score} <=> $a->{score} || $a->{id} cmp $b->{id}
    } @{$records};
    return \@ranked;
}

1;

__END__

=head1 NAME

App::Pattern::Collection - illustrative collection algorithms

=head1 CONTRACT

Inputs are prevalidated. ID matching is exact and case-sensitive. Result
containers are independent but record references are borrowed. C<by_id>
throws on duplicate IDs. C<ranked> assumes unique IDs and numeric scores.

=cut
```

For aggregation, choose a hash keyed by an unambiguous identity; do not join
arbitrary values with a delimiter unless collisions are impossible by contract.
For compound identities, nested hashes or explicit length-prefixed keys avoid
ambiguous concatenation. Avoid read-only chained dereferences that can
vivify missing intermediary keys; check existence/shape explicitly when
nonmutation matters. Use `keys`, `values` and sorted keys as appropriate;
`each` shares iterator state with the hash and is unsafe with interfering
iteration/mutation. Do not mutate sort inputs in a comparator. Use `cmp` for
strings (including identifiers with leading zeros) and `<=>` for validated
numbers. Do not rely on randomized hash traversal order.

If an expensive sort key is repeatedly computed by a comparator, consider a
precomputed key (decorate/sort/undecorate). Do not build extra arrays for cheap
comparisons without evidence. A binary search only makes sense on correctly
ordered random-access data; include sorting cost if not already ordered.
Avoid unnecessary recursion and unbounded queues; use a cursor rather than
repeated front deletion when that is clearer or measured useful. For graph
traversal maintain visited state and explicit depth/size limits.

**Verify:** exact identity, duplicates, zero, empty input, preserved order,
tie behavior, input nonmutation and realistic data sizes. Compare complete
CGI costs for a performance-motivated change.

## Reading and authority

[ALG] sorting, searching and data structures; [PC] arrays and hashes; [MP]
language and efficiency; [IP] references. Runtime: [perlref](https://perldoc.perl.org/5.26.3/perlref),
[sort](https://perldoc.perl.org/5.26.3/functions/sort),
[perldata](https://perldoc.perl.org/5.26.3/perldata).
See [REFERENCES](REFERENCES.md).
