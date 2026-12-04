# Progress ledger

## Current objective

Reusable Perl 5.26.3+ CGI application template ready to use as a Git
repository seed; no product-specific application is assumed.

## Decisions

- Core-only working CGI bootstrap; fixed routes and static trusted templates.
- No Node/npm, Tailwind browser CDN plus optional standalone production CSS,
  HTMX pinned CDN, local theme and custom JS.
- HTML5 Boilerplate-inspired HTML and Apache settings, public error pages,
  privacy-safe staging discovery files, SEO/GEO docs and examples.
- OpenCode V2 local configuration, default Flint free, provider OpenCode only,
  scoped work, no automatic model switching, independent Codex review.
- SQLite reference migration is not applied during CGI or installed on host.

## Completed

- Starter repository, instructions, standards, deployment and review docs.
- GET/HEAD and HTMX status vertical slice, error pages, config validation,
  local assets, baseline schema migration and Perl test harness.

## Verification

See docs/VALIDATION.md for the recorded packaging checks and their limits.
No production host, real customer data, external services or paid AI used.

## Next task when creating a project from this template

Decide actual application goals, name, deployment host, domain and first
vertical slice; record changes in CONTEXT.md and ARCHITECTURE.md. Run the
verification script on your target Perl and stage under Apache CGI. Keep the
starter non-indexable until a release review.

For every checkpoint, update objective, completed/active work, affected file
paths, accepted decisions, exact test commands/results, blockers and one
concrete next action. Remove superseded session notes; keep this file short
(under 200 lines).
