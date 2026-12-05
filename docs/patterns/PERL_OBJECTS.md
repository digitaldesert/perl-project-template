# Perl modules, objects and namespaces

CORE. Follow existing framework OO conventions when a framework is present.
The v3 starter uses ordinary blessed hash references. Do not introduce Moose,
Moo, Class::Tiny or a service container solely to write a small module.

Standalone `lib/App/Pattern/Counter.pm`:

```perl standalone
package App::Pattern::Counter;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Construct an independent counter with a validated initial value.
sub new ($class, @options) {
    die 'Invalid option pairs' if @options % 2;
    my %args;
    for (my $i = 0; $i < @options; $i += 2) {
        my $key = $options[$i];
        die 'Unknown counter option' if !defined $key || ref $key || $key ne 'count';
        die 'Duplicate counter option' if exists $args{$key};
        $args{$key} = $options[$i + 1];
    }
    my $count = exists $args{count} ? $args{count} : 0;
    die 'Invalid initial count' if !defined $count || ref $count || $count !~ /\A[0-9]{1,6}\z/;

    return bless { count => 0 + $count }, $class;
}

# Return the current numeric value without modifying state.
sub count ($self) {
    return $self->{count};
}

# Advance the counter by one and return the new value.
sub increment ($self) {
    die 'Counter limit reached' if $self->{count} >= 999999;
    return ++$self->{count};
}

1;

__END__

=head1 NAME

App::Pattern::Counter - example of explicit instance ownership

=head1 CONTRACT

Each object owns its count (0 through 999999). C<new> rejects unknown,
duplicate, undefined or malformed options; C<increment> throws at the limit
without changing state. C<count> and C<increment> return numbers on success. No global state or external resources are used.

=cut
```

Constructor rules: `$class`, then explicit positional args or a documented
option contract. A slurpy `%args` is concise for trusted calls but collapses
duplicate keys; use an array of pairs as above when duplicate rejection matters;
validate required dependencies once; inject existing request-local handles
and config; no I/O or network calls unless part of the documented contract.
Instance methods use `$self`; private helpers start `_`. Do not create getters
and setters automatically if they have no domain purpose. Prefer composition;
inherit only when an actual substitutable interface warrants it.

| Responsibility | Example namespace | File |
| --- | --- | --- |
| HTTP dispatch | App::Controller::Note | lib/App/Controller/Note.pm |
| Domain rule | App::Note::Service | lib/App/Note/Service.pm |
| Persistence | App::Note::Store | lib/App/Note/Store.pm |
| Import | App::Import::CSV | lib/App/Import/CSV.pm |
| Identity | App::Note::Identity | lib/App/Note/Identity.pm |

One word or recognized acronym per component; no `NoteStore` or `CSVImport`.
Exact package/path case; do not create empty namespace parents. These are
possible names, not required directories. Existing App::Web owns the starter's
routing; extend it for small read-only features before introducing controllers.
A module rename needs caller, dispatch, template, dynamic discovery and case
checks, not just a filesystem move. Do not edit vendor or protected Mojito code.

## Ownership and interface design

Prefer explicit methods over exposing internal hashes. Document whether a
returned reference is borrowed, a shallow copy or a new independent value;
never promise immutability for a mutable borrowed reference. A shallow hash
copy does not clone nested references. Do not deep-clone everything by default.
Use `Scalar::Util::blessed` and `->isa` only where a real class/interface check
is necessary; `ref` alone does not establish a usable interface. Use `parent`
with approved inheritance, not manual `@ISA` mutation. Avoid AUTOLOAD, global
singletons, lvalue accessors and destructor-driven commits in ordinary domain
classes. Avoid cyclic ownership; use weak references only for documented
non-owning links and test their lifetime. Do not inspect another class's blessed
hash or assume a framework object uses the same representation.

The one-word/acronym namespace convention is this project's stricter local
rule, not a requirement imposed by Perl or the cited OO books.

**Verify:** independent objects, required options, invalid input, public return
contracts, package/path case, no newly introduced dependencies or globals.

## Reading and authority

[OOP] native object model and inheritance; [MP] Object Oriented Perl; [PBP] chapters 15–17; [IP] references and objects. Runtime: [perlobj](https://perldoc.perl.org/5.26.3/perlobj), [perlref](https://perldoc.perl.org/5.26.3/perlref). See [REFERENCES](REFERENCES.md) for editions, scope and source links.
