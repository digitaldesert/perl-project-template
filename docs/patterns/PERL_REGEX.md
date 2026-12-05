# Regular expressions and literal text operations

CORE. Choose literal operators for literal operations and regular expressions
for actual patterns. Validate bounded input before matching. Never treat a
regular expression as a general parser for HTML, CSV, JSON or complex formats.
Use approved parsers for those grammars.

Standalone `lib/App/Pattern/Text.pm`. Inputs are decoded scalar strings, or
invalid input to be rejected; the sample defines an ASCII product-code domain.

```perl standalone
package App::Pattern::Text;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Return a bounded product code's components, or undef for invalid syntax.
sub product_code ($text) {
    return undef if !defined $text || ref $text || length($text) > 12;
    return undef unless $text =~ /\A([A-Z]{2,4})-([0-9]{1,7})\z/;
    return { prefix => $1, serial => $2 };
}

# Search literally, including characters that would be regex metacharacters.
sub contains ($text, $needle) {
    return index($text, $needle) >= 0 ? 1 : 0;
}

1;

__END__

=head1 NAME

App::Pattern::Text - illustrative bounded text operations

=head1 CONTRACT

C<product_code> returns a new hash or undef. Serial numbers remain strings
so leading zeros survive. C<contains> expects validated defined strings;
an empty needle matches, consistently with index semantics.

=cut
```

- Use `eq` for exact equality, `index` for substring and `substr` for slicing.
  For a literal within an otherwise necessary regex, quote it with `\Q...\E`.
- Use `\A` and `\z` for whole-string validation; `$` may match before a final
  newline. Use explicit ASCII ranges when the protocol is ASCII.
- Use noncapturing groups when a capture is unnecessary; use `/x` and comments
  for genuinely complex patterns, remembering whitespace/comment semantics.
  Extract captures only following a successful match. Do not rely on match
  variables from earlier operations.
- Avoid ambiguous nested repetitions and unconstrained backtracking on
  externally controlled strings. Bound input length and test long failing
  cases. Atomic groups or possessive quantifiers can change matching behavior;
  use only if proven equivalent under the contract. Avoid dynamic regex
  execution, `use re 'eval'` and substitution `/ee`.
- A constant regex need not be manually recompiled every loop; use `qr//` for
  reusable named expressions where it improves clarity. Never add `/o` to
  an interpolated pattern without proving its value must remain fixed.
- Distinguish Unicode case folding, code-point count and byte count. Do not
  assume `/i`, `\w` or `\d` implements an ASCII validation policy.

**Verify:** empty/undef, metacharacters, Unicode lookalikes, trailing newline,
leading zeros, max-length, adversarial nonmatches, capture results and no
mutation. Benchmark realistic matches and failures only if this is a hotspot.

## Reading and authority

[MASTER] advanced regex topics; [PBP] chapter 12; [PC] string and matching
recipes; [LP] regex fundamentals; [REGEX] deeper regex mechanics as further
reading. Runtime: [perlre](https://perldoc.perl.org/5.26.3/perlre),
[perlretut](https://perldoc.perl.org/5.26.3/perlretut),
[perlrecharclass](https://perldoc.perl.org/5.26.3/perlrecharclass).
See [REFERENCES](REFERENCES.md).
