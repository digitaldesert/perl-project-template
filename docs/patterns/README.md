# Canonical implementation patterns

Revision 3.0 — 2026-12-04. Baseline: the supplied pattern archive describing Perl project template v3 (the template itself was not supplied for this revision). These are recommended patterns for
adoption after the current independent reviews. They are not a second framework,
a new dependency list or a request to implement every feature.

## How to use this directory

Read root `AGENTS.md`, `CONTEXT.md`, and the standards required for the task.
Use the index below to load only the patterns relevant to the current change.
Inspect the actual code and tests before copying any pattern. Existing approved
project interfaces and mandatory rules take precedence. If a pattern conflicts
with them, report the conflict rather than silently replacing the architecture.
Reuse an existing module or helper first; do not create competing abstractions.
Copy the approach, not the example's domain names. Do not paste placeholders,
add unused layers, or install optional dependencies just to use an example.

**Status labels:** CORE = compatible with the starter's core-only design;
OPTIONAL = adopt only after the relevant application feature and dependencies
are authorized; MIXED = both. Examples marked as illustrative fragments depend
on stated prerequisites; only complete code blocks explicitly labelled
standalone are intended to be extracted as files. The examples are documentation,
not source code loaded by the application or served by the web server.

| Task | Read | Status |
| --- | --- | --- |
| Choose language features and module dependencies | [PERL_COMPATIBILITY](PERL_COMPATIBILITY.md) | CORE |
| Select data structures, sort, group or join collections | [PERL_DATA_STRUCTURES](PERL_DATA_STRUCTURES.md) | CORE |
| Match, parse or normalize text | [PERL_REGEX](PERL_REGEX.md) | CORE |
| Write functions, callbacks, comparisons | [PERL_FUNCTIONS](PERL_FUNCTIONS.md) | CORE |
| Create modules, objects and namespaces | [PERL_OBJECTS](PERL_OBJECTS.md) | CORE |
| Validate and normalize data | [INPUT_VALIDATION](INPUT_VALIDATION.md) | CORE |
| Implement business logic | [SERVICES](SERVICES.md) | CORE |
| Add routes and controllers | [CONTROLLERS](CONTROLLERS.md) | MIXED |
| Handle failures, logs, configuration | [ERROR_HANDLING](ERROR_HANDLING.md) | CORE |
| Read/write files or process input | [FILES_AND_ENCODING](FILES_AND_ENCODING.md) | CORE |
| Design persistence and record identity | [DATABASE_STORES](DATABASE_STORES.md) | OPTIONAL |
| Change SQLite schema | [MIGRATIONS](MIGRATIONS.md) | OPTIONAL |
| Add authentication or mutations | [SECURITY](SECURITY.md) | OPTIONAL |
| Render pages and metadata | [TEMPLATES_AND_SEO](TEMPLATES_AND_SEO.md) | MIXED |
| Add HTMX forms or fragments | [HTMX_INTERACTIONS](HTMX_INTERACTIONS.md) | MIXED |
| Style pages or add custom JS | [FRONTEND](FRONTEND.md) | CORE |
| Write regression and integration tests | [TESTING](TESTING.md) | MIXED |
| Plan or review any CGI change | [CGI_FIRST](CGI_FIRST.md), [CGI_SECURITY](CGI_SECURITY.md) | CORE |
| Bootstrap and dependency loading | [CGI_BOOTSTRAP](CGI_BOOTSTRAP.md), [PERL_DEPENDENCIES](PERL_DEPENDENCIES.md) | CORE |
| Cache and concurrent requests | [CGI_CACHING](CGI_CACHING.md), [CGI_CONCURRENCY](CGI_CONCURRENCY.md) | MIXED |
| Set resource limits and measure | [CGI_RESOURCE_BUDGETS](CGI_RESOURCE_BUDGETS.md), [CGI_BENCHMARKING](CGI_BENCHMARKING.md) | CORE |
| Bound body, query and parser | [CGI_REQUEST_LIMITS](CGI_REQUEST_LIMITS.md) | CORE |
| Prevent resource abuse and configure host | [CGI_ABUSE_PREVENTION](CGI_ABUSE_PREVENTION.md), [CGI_HOST_HARDENING](CGI_HOST_HARDENING.md) | CORE |
| Optimize CGI or dependencies | [CGI_PERFORMANCE](CGI_PERFORMANCE.md) | CORE |
| Resume work or prepare Codex review | [AI_HANDOFF](AI_HANDOFF.md) | CORE |

For example, a database-backed form needs CONTROLLERS, INPUT_VALIDATION,
DATABASE_STORES, SECURITY, TEMPLATES_AND_SEO, HTMX_INTERACTIONS and TESTING,
not every document in this directory. A pure function needs far fewer.

## Adoption without disturbing ongoing reviews

Extract the ZIP at the repository root; it adds `docs/patterns/` and `docs/template-integration/`.
Do not add the directory to the baseline while independent v3 evaluations
are still in progress. Use a new branch or adopt after the reviews. Once
approved, add this short section to AGENTS.md (not automatically applied):

> **Canonical patterns:** Before editing, consult `docs/patterns/README.md`
> and read only the pattern documents applicable to the change. Reuse the
> established implementation style and actual project interfaces. Patterns
> do not authorize new dependencies or supersede binding standards. Record
> justified deviations in the handoff. Do not preload the entire directory.

No change to opencode.json is necessary: avoid a glob that injects every pattern
on each request. Keep CONTEXT.md for actual project facts. When a pattern is
adopted into real code, keep the code, its tests and this documentation aligned.
See [VALIDATION](VALIDATION.md) for what was actually checked in this package.

## Engineering decision order

1. Establish the observable contract, invariants and failure behavior.
2. Use the simplest readable implementation compatible with 5.26.3 and the
   existing architecture. Preserve correctness, security and host portability.
3. Remove unnecessary queries, algorithmic work, copying and unbounded input.
4. Measure remaining performance choices on representative fresh CGI processes.
5. Verify behavior, dependency availability, formatting and the target runtime.

No book supersedes target-version Perldoc or binding project conventions.
Use [REFERENCES](REFERENCES.md) for the literature map and [REVIEW](REVIEW.md)
for the changes made in this revision. The new patterns are guidance, not a
requirement to add modules or layers. Existing root documentation is not included
in this ZIP; reconcile any conflict explicitly before adoption.

## Revision 3 integration

Read [template integration](../template-integration/README.md) and merge its AGENTS-CGI insertion after reviewing the actual template. The CGI-first and security gates are intended to be binding once adopted; detailed examples are not new dependencies. See [CGI_RESOURCE_BUDGETS](CGI_RESOURCE_BUDGETS.md) for proposed defaults and [VALIDATION](VALIDATION.md) for verification limits.
