# AGENTS.md — Perl project engineering contract

These are binding working rules for OpenCode, Codex and human contributors.
Read CONTEXT.md and inspect the actual checkout before editing. The starter
is a general Perl application, not a product-specific or installed Mojito framework.
Derived projects replace project facts in CONTEXT.md, not these engineering rules.

## Precedence and scope

- The user's explicit task and validated project requirements take precedence
  over general preferences. The Perl 5.26.3 floor, approved signature policy,
  exact .perltidyrc, function comments, namespace policy, Level 1 performance
  requirements, CGI dependency policy, repository boundaries and honest testing
  are mandatory. Narrowly document any approved exception.
- Write only within the current project. Preserve unrelated work and actual user
  changes. Never modify, rename or format protected framework modules (including
  lib/Mojito* when present), vendor/generated files, third-party dependencies,
  external symlink targets, sibling repositories or live data. Read framework
  interfaces when necessary. Do not commit/push/tag/deploy, upgrade production
  dependencies or run destructive migrations without authorization.
- Start with git status, the defined objective, a focused diff and relevant code,
  tests and docs. For inventory/audits use NUL-safe
  `git ls-files -z --cached --others --exclude-standard`; inspect relevant
  ignored first-party source too. Classify by extension, shebang, package and
  documented invocation (including extensionless script/ tools). Do not execute
  unknown candidates: perl -c executes BEGIN blocks and use statements.
- For nontrivial work state acceptance criteria, scope, affected files and
  implementation order. Work in complete vertical slices; don't redesign,
  mass-format or rename unrelated code. Investigate and test actual APIs;
  never invent framework commands, templates or behavior.

## Required Perl style

New modules, .cgi/.pl/.plx files, tests and first-party Perl tools start immediately
after the package declaration/shebang with:

```perl
use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';
```

The version declaration supplies strictness; no redundant use strict or
separate say/state imports. Signatures are the **only** generally permitted
experimental feature. Use 5.26.3-compatible positional signatures for every
new or substantively modified sub, method, constructor, lexical sub, callback
and named coderef; use $class/$self, never @_ inside signatured subs.
No later named-parameter syntax, native class, try/catch, infix isa, builtin::,
smartmatch/given/when/refaliasing or global warning suppression. Check callers,
arity, aliasing and dynamic dispatch before converting legacy signatures;
formatting alone must not convert argument behavior.

- **Namespaces:** one capitalized word per component or recognized uppercase
  acronym. App::Auth::Routes, App::Model::Invoice::CSV,
  App::Controller::Import::Catalogue. ImportInvoice is invalid. A module's
  declared package exactly matches its lib-relative path and case. No
  placeholder parent modules. Do not rename external modules or paths
  unrelated to Perl module identity. Use the migration process in
  CODING_STANDARDS.md before authorized renames; preserve route/template contracts.
- snake_case methods, subs and variables; private helpers prefixed underscore.
  Constants UPPER_SNAKE_CASE. Lexical variables/handles, explicit returns and
  errors, conventional constructor or approved existing OO convention.
  Avoid clever code, accidental mutation, globals and hidden state.
- Every substantive module states its responsibility and has public POD.
  Every created or modified function (including private helpers,
  accessors, callbacks, tests and significant anonymous functions) has an
  accurate adjacent explanatory comment or dedicated adjacent POD. Explain
  contract, risk or rationale rather than narrating syntax.
- The existing root .perltidyrc is authoritative and must not be changed
  merely to satisfy a formatter. Four spaces, no tabs, right-side opening
  braces, separate else/elsif lines, readable ~100-column target; one
  statement per line, checked continuation indentation. Preserve payload
  bytes, encoding, literals and operator precedence. Run exact-profile tidy
  on confirmed first-party Perl only; no generic formatter on templates/SQL.
- **Read CODING_STANDARDS.md before editing Perl** for canonical syntax,
  OO, return/argument conventions, error handling, namespace audit,
  migration and frontend examples. No later-Perl syntax or APIs.

## Performance and dependencies (mandatory)

Read docs/PERL_PERFORMANCE.md for the detailed Level 1 and Level 2 contract.
For new/substantive changes apply Level 1: appropriate data structures,
hash indexes for repeated lookups, early exit, hoist invariants, use references,
avoid unnecessary allocations, one-pass loops where appropriate, bounded
streaming, native Perl operations, bounded regex, no N+1 SQL or avoidable
CGI startup. Preserve ordering, definedness, encoding, validation, arithmetic,
transaction and security semantics. Consider Level 2 only where justified.
Do not expand unrelated work into an optimization project or automate deeper
manual tuning without authorization.

Traditional CGI launches a fresh process per request; compare total elapsed
time, CPU/memory and initialization, not only warm function microbenchmarks.
Prefer dependency-free built-ins where equivalent. Core does not imply pure
Perl or host availability; XS is neither inherently faster nor prohibited.
Reuse approved dependencies, assess the full dependency tree, ABI and actual
target interpreter, and use representative fresh-process evidence before
adding an otherwise unloaded dependency for speed. No new non-core runtime
dependency/XS build requirement solely for optimization without approval.
Never replace vetted security primitives or edit framework internals to avoid XS.

## Application, frontend and database boundaries

- Keep CGI thin; request lifecycle, route/controller validation, pure domain
  calculations, stores/persistence and rendering have separate responsibilities.
  No per-request schema changes, persistent-worker assumptions, arbitrary
  loading, redundant config parsing or business logic inside views/JS.
  Preserve actual framework interfaces and established dependency injection.
- **Only public/ is DocumentRoot.** Static resources live in public/assets/;
  no second root assets folder. Keep lib/, conf/, database/, templates/,
  script/, t/, docs/ and private runtime storage outside public/. Keep
  executable CGI name, mode and project-specific deployment shebang. This
  generic starter uses env perl; use the exact /usr/bin/perlml shebang when
  a derived project's shared host explicitly requires it. Do not silently
  switch its environment.
- HTML5 Boilerplate foundation, Tailwind CDN in development or standalone
  compiled CSS in production, HTMX and vanilla app.js. No Node/npm requirement
  or extra JS frameworks. One authored stylesheet public/assets/css/app.css
  contains theme tokens and shared rules. Optional generated Tailwind CSS is
  not a second hand-authored stylesheet. Preserve approved UI and branding.
  Four-space HTML/.tx/CSS; two-space JS/JSON per .editorconfig. No inline
  executable JS, unsafe HTML, duplicate listeners or duplicated document shell.
- Actual starter templates are trusted static HTML slots; never extend those
  into untrusted rendering. For derived dynamic Perl projects prefer the
  approved Text::Xslate TTerse .tx profile with {% %} delimiters (verify config),
  shared layout/includes and autoescaping. Do not assume an installed framework.
- Validate on the server, use current authenticated identity, scope every
  tenant-sensitive query, protect all mutations with CSRF and authorization,
  no mutation via GET. Use established cryptographic randomness, secure cookie
  and session handling, bounded uploads/private paths and generic errors.
  Robots/noindex are not access controls. Never expose secrets, live data,
  session material or private source to an unapproved model or tools.
- Stable numeric primary/foreign IDs, not display names. Where canonical
  entity resolution is required, use centralized normalized owner/domain-scoped
  identity (e.g. slug, external ID, barcode), explicit collision resolution
  and uniqueness constraints. Preserve stable record IDs and historical
  transactions, avoid delete/replace semantics or silent merges, retain
  established versioning, archival and audit contracts. Use bound DBI,
  reusable request-local connection, short transactions and ordered immutable
  migrations; see docs/DATABASE.md and CODING_STANDARDS.md. Test on isolated
  databases, never production.

## CGI-first and defensive engineering

All implementation, refactoring and reviews target fresh-process native CGI, Perl 5.26.3 and ordinary shared hosting. Correctness, security, portability and maintainability are mandatory. Minimize work per request; do not assume persistent processes or infrastructure.

Before planning substantial changes, consult `docs/patterns/CGI_FIRST.md` and `docs/patterns/CGI_SECURITY.md`. For any CGI-facing change also consult `docs/patterns/CGI_REQUEST_LIMITS.md` and relevant patterns. Identify route and method contracts, existing reusable code, security boundary, resource budgets, direct/transitive dependency cost, initialization order, algorithms, queries/locks, filesystem/network work, caching, memory and concurrent request impact. Record material decisions and test plan; keep trivial changes proportionate. No unbounded operations or hidden architecture/dependency changes.

Apply CGI-01 through CGI-30 and SEC-CGI-01 through SEC-CGI-16 where relevant. Static-first for public content; minimal bootstrap and fixed dispatch; reject invalid requests before expensive loading or parsing. Reuse request-local objects and DB connections; no per-process cross-request state. Avoid needless session writes, queries, subprocesses and runtime discovery. Apply suitable Level 1 optimizations; justify and verify Level 2; Level 3 remains manual approval only. Compare XS/pure Perl using whole-request measurements. No speculative claims.

All routes need explicit methods, byte/field/complexity budgets and failure behavior. Read-only starter stays GET/HEAD; no POST, upload, decompression or other mutations enabled until authorized. Check `CONTENT_LENGTH` before reading `STDIN`, enforce trusted per-route byte ceilings, supported media/encoding and exact bounded reads; enforce parser limits before parsing. Preserve auth, CSRF, ownership, safe cookies, escaping, bound SQL, fixed dispatch and private storage. Reject excess with correct safe statuses, no side effects, no raw diagnostics. Limit query results, database waits, network I/O, logs, caches, uploads, expansion and external side effects. Never implement a homemade security primitive to improve speed.

Require actual host body limits, slow-client handling, provider rate/concurrency protection and account budgets when available; document unavailable controls and release risk. No server/vhost-only directives in .htaccess. Do not assume IfModule makes a directive permitted. No application-level limiter based on process memory, unbounded state or sleep. Use trusted proxy configuration and durable, bounded atomic quotas where approved. No new infrastructure without explicit authorization.

Before completion, verify normal/boundary/failure paths, no unauthorized side effects and cheap rejection without unnecessary services; test fresh CGI processes, exact target interpreter, and actual HTTP host semantics. For performance changes compare equivalent baselines, record measurements and limitations. For security changes record budgets, enforcement layer, abuse tests and provider gaps. Do not claim production readiness without required target validation. Read only applicable detailed patterns, not the entire library. Existing project standards and verified security constraints remain binding.

## Work, verify, checkpoint

1. Read PROGRESS.md and relevant ARCHITECTURE.md, CODING_STANDARDS.md,
   docs/PERL_PERFORMANCE.md, QA_CHECKLIST.md and domain docs; inspect current
   interfaces, tests, templates, migration state and dependencies.
2. Implement smallest complete scope, with documented function contracts,
   approval for new dependencies, tests of success/failure and preserved
   invariants; no unimplemented code or invented APIs.
3. Run `perl script/verify.pl` and relevant tests, exact-profile tidy checks,
   compatibility/security/route/template checks; use actual target Perl where
   available. Validate namespace/path case, CGI mode/shebang, and formatting.
   Compare complete diff; never lower tests, suppress errors or claim unrun
   checks passed. Benchmark only where performance claims/design warrant.
4. Update CONTEXT.md on verified architecture/schema/URL/host/critical contract
   changes only; keep AGENTS stable. Update PROGRESS.md at meaningful milestones
   or before switching models. Follow docs/AI_WORKFLOW.md for independent Codex
   review. Do not claim independent review unless performed.
5. Report changed files, exact commands, Perl/tool versions, source inventory
   and exclusions when applicable, relevant tests/results, known exceptions,
   unverified target/deployment/browser/dependency checks and remaining risks.
   Preserve unrelated and framework code. No push/deploy/migration without consent.

The repository is authoritative. Do not import another project's specific
financial rules, routes, table names, branding or shebang as universal requirements.
