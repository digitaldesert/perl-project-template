# Coding standards — Perl 5.26.3+

This document expands the mandatory AGENTS.md rules with canonical examples.
It applies to first-party code in this repository and derived applications.
CONTEXT.md records project-specific facts; the actual checkout and its
accepted public contracts are authoritative. Do not apply examples to protected
framework/vendor code or copy an example as if its domain already exists.

## 1. Language version and preamble

In every new Perl module, immediately after the package declaration; in scripts
and tests, after the shebang if present and before imports:

```perl
use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';
```

`use 5.26.3` enables strictness and its feature bundle. Do not redundantly
add use strict; do not globally turn warnings off. Use `use utf8;` only
when source contains Unicode literals (it does not decode external data).
Do not use new native classes, modern named signatures, infix isa, builtin::,
try/catch, smartmatch/given/when, switch, declared_refs, refaliasing or
experimental bitwise semantics. Only signatures are generally authorized
experimental features. Consult the exact target-version perldoc:
https://perldoc.perl.org/5.26.3/perlsub and
https://perldoc.perl.org/5.26.3/perlfunc .
Verify minimum versions and core module availability on the actual interpreter.

The cpanfile is a dependency-manifest DSL, not an executable module or script;
follow its actual evaluator and do not compile it directly as application Perl.

Module order: package, preamble, optional justified pragmas, explicit core
imports, CPAN imports, application imports, constants, public functions,
private helpers, terminal `1;` and POD. Keep compile-time side effects minimal.
Use one convention for constructors throughout a project. Never mix OO systems
or add an OO framework just to avoid a small existing constructor.

## 2. Canonical Perl implementation and signatures

Use signatures on every newly created or substantively modified method, function,
constructor, accessor, test helper, lexical sub and significant callback. In Perl
5.26.3, positional scalars, default expressions and one trailing slurpy array or
hash are supported. Explicit empty () checks zero arguments; match callback
invocation, do not guess its arity. Do not read @_ in signatured functions,
use implicit &sub forwarding, or use later named-signature syntax.

```perl
package App::Invoice::Store;

use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Construct a request-local store with an approved database handle.
# The calling service owns the transaction and authenticated owner context.
sub new ($class, %args) {
    die 'Database handle required' unless $args{dbh};
    return bless { dbh => $args{dbh} }, $class;
}

# Retrieve one owned invoice; return undef when it does not exist.
# Caller validates positive integer IDs and resolves owner_id from the session.
sub find_by_id ($self, $owner_id, $invoice_id) {
    return $self->{dbh}->selectrow_hashref(
        'SELECT id, total_cents FROM invoices WHERE owner_id = ? AND id = ?',
        undef,
        $owner_id,
        $invoice_id,
    );
}

1;

__END__

=head1 NAME

App::Invoice::Store - request-local, owner-scoped invoice retrieval

=head1 CONTRACT

C<find_by_id> returns a row hash reference or undef; database failures
follow the configured handle's error contract. The caller owns transactions.

=cut
```

This is a future pattern, not an installed invoice feature or DB dependency.
Use the actual application's ownership model, names and schema.

```perl
# Return at most one caller-selected match without scanning later records.
sub first_match ($records, $wanted) {
    for my $record (@{$records}) {
        return $record if $record->{id} eq $wanted;
    }
    return;
}

# Default only when the caller omits the second positional argument.
sub page_size ($requested, $default = 25) {
    return defined $requested ? $requested : $default;
}

# Keep a callback's calling convention explicit; callbacks taking extra
# framework arguments must declare them or an intentional trailing slurpy.
my $predicate = sub ($record) {
    return exists $record->{id};
};
```

Use `$class` for constructor invocant, `$self` for instance methods. For
substantial records accept array/hash references; do not flatten/copy entire
collections unless ownership/aliasing requires it. Prefer simple named
arguments via %args where appropriate, validate unknown/required parameters
when part of the contract. Optional defaults apply to omitted parameters, not
automatically to explicit undef. Do not change arity or mutation semantics.

Legacy `my ($self, ...) = @_;` can remain during purely cosmetic formatting
or documentation. Converting a signature is a behavior change: inspect all
callers, optional counts, prototypes, inheritance, aliasing, dispatch, callbacks
and public return context, then test. Deliberate exceptional legacy interfaces
may remain with a narrow documented compatibility reason. Use an intentional
unnamed invocant or slurpy only when a real interface calls for it.

### Naming, values and control flow

- Subroutines, methods, variables: snake_case, private helpers _snake_case,
  constants UPPER_SNAKE_CASE. Descriptive names; no arbitrary abbreviations.
- Lexical variables/handles, focused subroutines, explicit arguments and return
  contracts. One consistent representation for missing versus empty vs zero;
  choose defined, //, exists and boolean deliberately.
- Early guard clauses for invalid input; right-side opening braces, separate
  else/elsif, one statement per line. Prefer straightforward conditionals
  and loops over hidden mutation, clever chains or excessive indirection.
- Use `eq`/`ne` for strings and `==`/numeric comparisons for numbers;
  distinguish literal search `index(...) >= 0` from regex semantics.
  Do not replace low-precedence or with || mechanically.
- Use lexical handles and three-argument open, checked read/write/close,
  trusted paths, explicit :raw / encoding at boundary, no shell
  interpolation. Prefer Path::Tiny where approved and appropriate;
  App::Files is a deliberate core-only bootstrap exception.
- Decode external text once, encode once at output; preserve byte payloads,
  locale/Unicode semantics, CSV multiline fields and exact numeric units.
- Avoid implicit globals, symbolic references, two-argument open, arbitrary
  string eval, bareword handles, unnecessary imports and package-scoped mutable
  state. Use list-form system or a vetted library for subprocess work.
  Use block eval with captured failure, checked return and generic public
  response; don't expose paths, user data, exceptions, SQL or credentials.
- Preserve ordinary scalar/list/void context and return meanings. Explicit
  return for values; use return for void functions, not a fabricated result.

## 3. Exact formatting and documentation

The tracked .perltidyrc is the sole Perl profile. Check version and presence
before use; don't change the profile, use another global profile or run on
foreign code. The supplied profile targets 100 columns; do not import the
400-character ceiling from a different project. Follow the actual profile
for parentheses, braces, continuations and indentation. Four spaces, no
indentation tabs, right-side opening braces, separate else/elsif lines, one
statement per line, logical blanks, final newline, no trailing whitespace.
Human-readable comments and lines may justify a narrow exception, not a
blanket replacement formatter.

```sh
perltidy --version
perltidy -pro=.perltidyrc -b -bext='/' lib/App/Web.pm
perltidy -pro=.perltidyrc -st lib/App/Web.pm | diff -u lib/App/Web.pm -
```

Run on explicit, confirmed first-party Perl files, including .pm/.pl/.plx/.cgi/.t
and Perl extensionless tools. Keep formatter backups out of source.
If tool/version mishandles signatures or alters semantics, stop and report.
Use BEGIN/END UNTIDY markers only for a small documented exception. Protect
__DATA__/__END__ payload bytes, heredocs, encoded data, regex and whitespace
semantics. Never format Mojito (when present), third-party dependencies,
generated files, fixtures, SQL, JS, CSS or TTerse with Perl::Tidy.
Perl::Critic is a conservative advisory starting profile; never "fix"
a diagnostic by weakening the mandatory signature or version contract.

Every substantive module has a concise purpose and public POD. **Every created
or modified function has its own immediately preceding
explanatory comment or adjacent dedicated POD**, including private helpers,
accessors, test helpers, callbacks, significant anonymous functions and
coderefs. Explain arguments/return/error/side effects when relevant,
trust boundaries, units and business assumptions. Inline comments explain
non-obvious *why*: e.g. auth, filesystem safety, transactions, rounding,
encoding, optimization, retry and error recovery. Avoid stale or tautological
narration. Audit legacy undocumented functions only within authorized scope.

## 4. Perl modules: single-word namespace architecture

Every first-party .pm stem/component begins uppercase and represents **one
word or a recognized acronym**. Ordinary words initial uppercase and remaining
lowercase; recognized acronyms DB, HTTP, HTTPS, HTML, JSON, CSV, SQL, API, XML,
URI, CGI and similar established initialisms remain uppercase. Do not invent
an acronym to bypass the policy. No underscores, hyphens, lowercase initial,
or multi-word Camel/PascalCase concatenations. This is a project convention,
not a Perl grammar requirement. It does NOT apply to functions, variables,
URLs, templates, SQL identifiers or non-module assets.

| Noncompliant name | Compliant name and path |
| --- | --- |
| App::ImportInvoice | App::Import::Invoice — lib/App/Import/Invoice.pm |
| App::DatabaseManager | App::Database::Manager — lib/App/Database/Manager.pm |
| App::Model::InvoiceLineItem | App::Model::Invoice::Line::Item — lib/App/Model/Invoice/Line/Item.pm |
| App::Model::CSVImporter | App::Model::CSV::Importer — lib/App/Model/CSV/Importer.pm |
| App::Controller::purchase | App::Controller::Purchase — lib/App/Controller/Purchase.pm |
| App::AuthRoutes | App::Auth::Routes — lib/App/Auth/Routes.pm |
| App::AuthStore | App::Auth::Store — lib/App/Auth/Store.pm |
| App::Controller::ImportCatalogue | App::Controller::Import::Catalogue — lib/App/Controller/Import/Catalogue.pm |

Primary package exactly matches library-root-relative path including case.
Reuse meaningful architectural families; no duplicate/synonymous hierarchies,
blind splitting or empty intermediary modules. A namespace directory may
coexist with a real parent module; it does not require a parent .pm.
Respect application root chosen in CONTEXT.md. No modification of
protected Mojito/CPAN/vendor/generated modules to satisfy naming.

### Authorized namespace migration protocol

1. Inventory all first-party source, packages, dependencies and dynamic
   consumers; prepare explicit old->new package and path mapping, collisions,
   casing, legacy exceptions; don't rename during unrelated bug fixes.
2. Move, don't duplicate. Update package declarations, use/require,
   inheritance, exports, qualified calls, class strings, DI/discovery, tests,
   docs, configuration/persisted references and __PACKAGE__/__FILE__,
   ref/isa-sensitive uses. Don't blindly replace unrelated text.
3. Inspect actual router/framework controller discovery, dispatch, handler
   registration, path mapping and template resolution. Preserve URLs, action
   names, auth/CSRF, renderer layout paths and output, including dynamic
   references. Use documented application-side mechanisms; no framework edits.
   If supported dispatch cannot accommodate nested classes, report a narrow
   exception rather than silently changing public behavior.
4. On case-insensitive filesystems use a temporary intermediate Git path if
   needed. Check no duplicates/stale references, no unauthorized aliases.
5. Compile with appropriate library roots, verify path case, role/route/
   template/security regressions and whole suite; record approved architecture/
   CONTEXT changes and unresolved compatibility exceptions.

## 5. Architecture, security and dependency choices

Thin CGI and route/controller actions; parse requests once, validate/orchestrate
at HTTP boundary, inject approved context, services/calculators own pure domain
rules, stores own database work, renderer/view helpers own presentation.
Do not recreate existing layers. Prefer SOLID responsibilities, explicit
lifetime/ownership, composition and convention over configuration. No generic
registry/container/middleware without a real requirement. Keep optional
modules lazy only when registration and runtime behavior permit.

This core-only starter has no Mojito, Xslate, DBI or session implementation.
For dynamic applications the approved existing framework takes precedence.
Common candidates: Mojito; CGI::Tiny, Text::Xslate (TTerse), Path::Tiny,
Log::Tiny, DBI and approved driver, SQL::Tiny when warranted; Routes::Tiny or
Router::Boom (choose one per project); Config::Tiny::Singleton and
Class::Tiny::Chained only where selected. Do not install or assume APIs.
Wrap third-party behavior behind an application-owned interface where
appropriate. See docs/PERL_PERFORMANCE.md for mandatory Level 1 and Level 2,
core/XS, startup and measured-performance criteria.

Validate typed input, length/range/encoding, exact route/method and file/SQL
identifiers. User/tenant identity comes from trusted session, never hidden
form fields or URL parameters as authority. Authorize every read/write,
including image, export and fragment routes. CSRF for every mutation,
including logout and HTMX (framework route flag plus hidden form token
when that framework uses them). No GET mutations. Secure HttpOnly/Secure/
SameSite cookies, regenerate tokens on login, use vetted CSPRNG, never rand.
Use established password hashing (Argon2id where supported), upload
size/type/pixel bounds, generated private filenames and owner checks.
Safe generic errors, meaningful private logs without sensitive contents,
escape per context, no raw untrusted template interpolation.
Keep live config, private INIs, DB, sessions, logs and uploads outside public/.

## 6. Database conventions and SQL formatting

See docs/DATABASE.md for identity, migrations, connection and transaction
contract. Use stable numeric primary and foreign keys for joins. Names are
display data, not universal unique keys. Canonical entity resolution uses
a centralized, Unicode-aware normalizer and resolver when the domain needs it;
scope uniqueness to actual owner/tenant and meaningful distinguishing
attributes. Validate owned ID, external ID/barcode/supplier code and slug;
detect conflicting or ambiguous candidates and ask for explicit resolution,
not fuzzy merge. Preserve legitimate repeats, historical transactions, ID
relationships and owner-entered details; don't replace referenced rows using
INSERT OR REPLACE. Use unique constraints and transactions for idempotent
confirmation. Keep precision, currency/units/rounding policy explicit and
calculator authoritative. Use short request-local DB connections, DBI
placeholders, allowlisted dynamic identifiers, optimistic versions and
soft archive/audit retention where actually required. Never invent a product's
retention count, data-sharing model or financial policy.

SQL is manually formatted (Perl::Tidy does not apply). Uppercase keywords
and types; lowercase snake_case schema identifiers; four spaces; one table
column/constraint per line, end-of-line commas, blank lines between statements.
CREATE INDEX then ON on separate lines; partial WHERE on its own line.
Split ALTER TABLE before ADD COLUMN; longer INSERT/SELECT lists in logical,
aligned groups. Do not change literals, identifiers, constraint order or
semantics for format. Leading -- comment states purpose and required
predecessor; precede substantive CREATE/INDEX/ALTER/data change/rebuild with
intent/retention/ownership/rollback rationale. Comments own lines without
semicolons for migration harnesses that strip comments.

```sql
-- Migration 002 follows 001 and adds owner-scoped catalog identity.
-- The owner ID and normalized slug jointly identify the canonical record.
CREATE TABLE catalog_items (
    id INTEGER PRIMARY KEY,
    owner_id INTEGER NOT NULL,
    slug TEXT NOT NULL,
    name TEXT NOT NULL,
    UNIQUE (owner_id, slug)
);

-- Support owner-scoped listing in the approved sort order.
CREATE INDEX catalog_items_owner_name_idx
    ON catalog_items (owner_id, name);
```

Illustrative SQLite SQL, not a deployed migration. Actual DB needs owner
foreign key, ledger, validated rollback/transaction and domain constraints.
Never modify applied migrations except explicit formatting-only approval
with checksum check and before/after equivalence in disposable DB.
Use actual predecessor, apply new migration once with backup/restore plan
and host migration tool; no fabricated migration CLI.

## 7. HTML, CSS, JavaScript, HTMX and renderer conventions

Use semantic server-rendered HTML: lang, charset, viewport, one shared layout,
descriptive headings, accessibility labels, focus and keyboard/viewport
behavior. Keep four-space HTML and .tx indentation, no tabs/trailing space,
logical blank lines and final newline; no minified authored markup. Preserve
classes, IDs, forms, names/values, event bindings, includes, whitespace-
sensitive text and escaping. No generic HTML formatter over a TTerse template.
Never change existing UI design, branding, URLs or layout merely for
format/style. No framework brand in a derived application's UI.

When a derived project uses **Text::Xslate TTerse**, verify the actual renderer
configuration. Preferred configuration uses `{% %}`, `.tx`,
`syntax = "TTerse"`, HTML output and no implicit line syntax.
Use shared layout/header/footer and scoped page/fragment data. Example:

```text
{% WRAPPER "layouts/default.tx" %}
    <main class="page-shell">
        <h1>{% page_title %}</h1>
    </main>
{% END %}
```

The example is conditional on the chosen framework and config; the core-only
starter uses static .html templates and trusted composition only. Don't create
a second full document shell for every view. Verify configured layout
resolution, route dispatch, escaping and template compile/render tests.
Error pages should be standalone when runtime/framework failure requires it.
Never use untrusted "raw" output or ad hoc template language/eval.

One **authored** application stylesheet at public/assets/css/app.css, with
clearly commented theme token (:root) and shared rule sections. Prefer
Tailwind utilities with literal names, theme variables, mobile-first
layout and accessible states. Four-space CSS indentation, kebab-case tokens,
no scattered styles, !important or embedded/inline styles without a justified
exception. Optional generated tailwind.css is compiler output only; never
edit it manually. No separate assets folder at repository root.

HTMX enhances ordinary same-origin links and forms; use complete HTML for
ordinary requests, fragments for explicit HX-Request, Vary and appropriate
private/no-store response headers. Use server-side auth/CSRF and validation
even on fragment requests; avoid hx-on, eval, hx-vals/js and script injection.
app.js contains minimal custom vanilla JS; use strict mode, const/let,
camelCase, meaningful function comments, delegated listeners registered once,
textContent/createElement rather than unsafe innerHTML. Two spaces, double
quotes, semicolons (consistent with supplied .editorconfig for JS/JSON).
No Node/npm, jQuery, React or other framework for ordinary interactions.
Keep no-JS fallbacks, loading/errors and accessible status announcements.
See DESIGN_SYSTEM.md and docs/SEO_GEO.md.

## 8. Verification and review

Inventory first-party Perl with Git null-delimited paths and relevant ignored
files; classify by extension/package/shebang; no accidental compile-time
execution of untrusted candidates. Run exact formatter and syntax checks of
confirmed changed files; `perl script/verify.pl` and `prove -Ilib -lr t`.
Use deterministic synthetic fixtures and temporary private DBs. Test success,
failure, missing/zero/empty, boundaries, malformed input, caller arity,
owner isolation, CSRF, concurrency and historical data where applicable.
Validate route and template functionality (not only syntax), case-sensitive
package paths, public resources, migration predecessor, shebang/mode and
fresh-process CGI. Do not weaken tests. Check actual Perl/tool/dependency
versions, use target 5.26.3 and newer supported version where possible,
record what was not verified. No unauthorized repo-wide formatting,
namespace migration, deploy or performance tuning.
