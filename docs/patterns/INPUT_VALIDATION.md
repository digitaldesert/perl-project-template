# Input validation and canonical identity

CORE. Separate parsing, validation, normalization and authorization. Validate
at a trusted server boundary; client checks only improve feedback. Do not accept
an owner ID from a form as evidence of authority.

Standalone `lib/App/Pattern/Validation.pm`. This example domain deliberately
uses short ASCII identifiers, not a universal title/Unicode slug policy.

```perl standalone
package App::Pattern::Validation;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Validate a bounded positive integer ID and return it as a number or undef.
sub positive_id ($value) {
    return undef if !defined $value || ref $value;
    return undef unless $value =~ /\A[1-9][0-9]{0,8}\z/;
    return 0 + $value;
}

# Normalize an ASCII label only for this explicitly ASCII identity domain.
# Return undef for invalid input; do not silently erase Unicode distinctions.
sub ascii_slug ($value) {
    return undef if !defined $value || ref $value || length($value) > 80;
    return undef unless $value =~ /\A[A-Za-z0-9 _-]+\z/;
    my $slug = lc $value;
    $slug =~ s/[ _-]+/-/g;
    $slug =~ s/\A-+|-+\z//g;
    return length($slug) ? $slug : undef;
}

# Validate an already decoded, single-line human title; preserve Unicode.
sub title ($value) {
    return undef if !defined $value || ref $value || length($value) > 120;
    return undef if $value =~ /[\p{Cc}\p{Zl}\p{Zp}]/;
    my $title = $value;
    $title =~ s/\A\s+|\s+\z//g;
    return length($title) ? $title : undef;
}

1;

__END__

=head1 NAME

App::Pattern::Validation - illustrative bounded scalar validators

=head1 CONTRACT

Functions return a validated scalar or undef, never a raw error message.
Inputs have already been decoded once by the request parser. Numeric IDs
are limited to the example domain's nine digits; use the actual schema range.
C<ascii_slug> is not a Unicode transliteration or identity resolver.

=cut
```

For Unicode identities, explicitly choose normalization/case-folding policy,
locale assumptions, allowed character set, meaningful variants and collision
handling. Check the target Perl's Unicode behavior. Preserve display names
separately. Do not derive identity from similarity or strip size/flavour/unit
information. Database uniqueness must enforce the same scope.

Use field-level errors with stable machine codes and safe messages; return all
relevant errors without echoing sensitive data. A controller handles HTTP
status and view context. Reject malformed input, duplicate scalar fields,
unsupported content types and oversized bodies before domain processing.
Do not silently repair malformed encodings or coerce arbitrary strings to zero.

## Boundary and normalization decisions

Limit raw bytes before decoding; then validate character counts and field
shape. A title length here counts Perl characters (not grapheme clusters or
UTF-8 bytes). Cc, Zl and Zp reject controls and Unicode line/paragraph
separators for the single-line title. This does not remove all format
characters; define a separate domain policy for bidi controls and invisibles
where warranted. Do not indiscriminately strip legitimate Unicode characters.
For an ASCII protocol prefer `[0-9]` and explicit ASCII letter ranges; `\d`,
`\w` and case-insensitive matching can include Unicode characters.

Keep absent, empty and null values separate for PATCH/update semantics. Bound
arrays, nesting, field counts and decoded sizes; reject repeated scalar fields
before flattening a parsed parameter list into a hash. Validate numeric syntax
and range before coercion; never use `looks_like_number` alone for integer
money, IDs or finite-value contracts. Use explicit limits that fit the host
integer range and schema. Never evaluate a request-supplied regex.

For Unicode keys consider NFC via `Unicode::Normalize` and `fc` only if chosen
by the domain; normalization and case folding may collide or expand strings.
Record the policy/version and plan collision checks when changing it. Retain
original display text; never silently merge records. See PERL_REGEX.

**Verify:** missing, empty, zero, negative, whitespace, references, oversized,
control characters, non-ASCII, boundary lengths and intentional collisions.

## Reading and authority

[LP] regular expressions and Unicode-related language topics; [PC] strings and pattern matching; [PBP] chapters 4 and 12. Runtime: [perlre](https://perldoc.perl.org/5.26.3/perlre), [perlunicode](https://perldoc.perl.org/5.26.3/perlunicode), [perlsec](https://perldoc.perl.org/5.26.3/perlsec). See [REFERENCES](REFERENCES.md) for editions, scope and source links.
