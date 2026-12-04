# Engineering standards

## Perl 5.26.3+

### Module structure and naming

Use this order: package, version, pragmas, core imports, CPAN imports, local
imports, constants, public methods, private helpers, terminal 1, POD. Explicit
`use utf8;` only when source contains Unicode literals; it does not change
I/O encoding. Decode text on ingress and encode on egress exactly once.
The read-only starter reads trusted UTF-8 HTML bytes and emits bytes as UTF-8.

```perl
package App::Invoice::Store;

use 5.026003;
use strict;
use warnings;

sub new {
    my ($class, %args) = @_;

    die 'Database handle required' unless $args{dbh};
    return bless { dbh => $args{dbh} }, $class;
}

sub find_by_id {
    my ($self, $id) = @_;

    return $self->{dbh}->selectrow_hashref(
        'SELECT id, total FROM invoices WHERE id = ?',
        undef,
        $id,
    );
}

1;
```

This is a convention example, not an installed invoice module. The caller
validates IDs and checks permissions; the store owns SQL. A public module
also documents parameters, result, errors and side effects with POD.

- App::Auth::Routes, App::Auth::Store, App::Import::Catalogue, App::Invoice::CSV:
  prefer meaningful namespace boundaries over concatenation like AuthRoutes.
- File names: `lib/App/Invoice/Store.pm`; scripts `scripts/import.pl`;
  `t/10-invoice-store.t`; lowercase kebab-case for non-Perl web assets.
- Four spaces, 100-column target, consistent Perl::Tidy profile. Group imports
  logically and use blank lines to mark steps; no trailing whitespace.
- snake_case for methods/variables; private helpers prefixed underscore;
  use lexical scope and explicit arity/return with `my ($self, $arg) = @_;`.
  Avoid implicit globals, overloading surprises, symbolic refs, bareword
  handles, two-argument open, unnecessary context-dependent returns.
- Use `eq` for string comparison, `==` for numbers; handle missing, empty and
  zero distinctly using defined and // where appropriate.
- Prefer readable loops, guards and named helper methods over clever regexes,
  chained side effects or dense one-liners. Comments explain intent and risks.
- No post-5.26 language features or APIs (modern signatures, `class`,
  modern try/catch syntax, etc.). Exceptions use block eval and explicit
  error handling; never eval untrusted strings. Preserve useful internal
  diagnostics without exposing details to clients; avoid logging secrets.
- Use core modules where sensible; prefer small maintained modules for a real
  need. Assess full dependency graph, XS buildability, startup, memory and
  security on the target host; do not assume pure Perl always faster.
  Add runtime modules and minimum versions to cpanfile only with approval.

### Structure and SOLID

Separate responsibilities, depend toward domain contracts, inject dependencies
where testing or lifetime boundaries matter, favor composition over inheritance.
Don't create a container, factory, service registry, middleware pipeline or
repository layer before a proven requirement. Thin controllers validate inputs
and invoke services; stores handle persistence. Pass request context explicitly.
Prefer convention over configuration with clear, documented behavior.

Recommended stack when a growing app justifies it (not installed in this
starter): CGI::Tiny for request/response handling, Text::Xslate for escaping
templates (choose one syntax and record it; Kolon is the CGI-profile default),
Path::Tiny for file operations, Log::Tiny for logging, DBI and an approved
driver, SQL::Tiny if a small query builder is warranted. Router::Boom or
Routes::Tiny are project choices, not both by default. Config::Tiny or
Config::Tiny::Singleton, Class::Tiny::Chained and other stacks are optional
architecture decisions; never mix config or OO styles silently. A project
using Mojito can replace the starter adapter through an explicit integration,
not guessed APIs.

### Storage and security

Validate external inputs at the boundary: type, length, range, allowed values,
encoding. Never rely on browser validation. Use bind parameters for values;
allowlist dynamic identifiers. Transactions around logical changes; clear
transaction ownership. No data or schema writes per read-only CGI request.
For file IO use trusted paths, lexical handles and safe atomic writes;
never accept path traversal or shell strings. Prefer Path::Tiny once approved.
Use established authentication and password-hashing libraries, secure
HttpOnly/Secure/SameSite cookies as appropriate, server-side authorization and
CSRF, and request size limits for any future write/upload features.

## HTML / CSS / JavaScript

- Semantic HTML5 with lang, charset, viewport, logical headings, labels,
  keyboard navigation and focus states. Real links/forms remain functional
  without JavaScript. Return full page for ordinary request and fragments
  only for explicit HX-Request. Never use that header for authorization.
- Utility classes from Tailwind; reusable design tokens centralized in
  public/assets/css/theme.css; CSS in public/assets/css/app.css for genuinely
  shared base styles. No inline styles or one-off color systems. Prefer
  static complete utility strings rather than dynamically concatenating them.
- HTMX for declarative server interactions; custom framework-free JS in
  app.js, strict mode, const/let, named functions, delegated event handlers,
  textContent/createElement for untrusted text. No inline handlers, eval,
  hx-vals/js or hx-on. Disable HTMX script/eval features by default.
- 2-space indentation, double quotes in HTML attributes and JS, semicolons in
  JS, kebab-case CSS identifiers, camelCase JS names. HTML IDs unique.
- Avoid layout jumps, unusable error states and auto-focus surprises; support
  reduced motion and keyboard-only navigation. Test modern desktop/mobile.
- Server-render content and metadata; no client JS dependency for indexing.
  See docs/SEO_GEO.md and DESIGN_SYSTEM.md.

## Tests, change control and dependencies

Each public behavior needs success and failure tests under t/. Use Test::More,
small synthetic fixtures, isolated temp dirs and deterministic assertions.
Don't lower assertions or silence failures to pass. Keep network and live
database optional and separate. Use scripts/verify.pl, perltidy, and Perl::Critic
severity 5 as starting tooling; address useful findings without forcing
unrelated changes. Add higher-severity policy changes by agreement.

Commit small logically related changes with useful messages. Never commit
credentials, runtime databases, logs, vendor caches or production datasets.
Maintain project docs and migration ledger with the code they describe.
