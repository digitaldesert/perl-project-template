# Progress ledger

## Objective

Reusable Perl 5.26.3+ CGI project template, regenerated from the user's
updated template.v1 ZIP and anonymized reusable engineering conventions
from a mature Perl application. No product-specific business domain.

## Accepted decisions

- Single-word hierarchical module namespaces, 5.26.3 signatures and exact
  preamble, mandatory comments/POD, preserve the supplied .perltidyrc.
- Level 1 performance mandatory, Level 2 conditional, no deeper manual
  tuning without approval; CGI-aware core/XS dependency policy.
- Preserve singular script/ and one authored app.css, no root assets/,
  supplied icon files and H5BP config. No Node/npm. Optional private compiler
  input under script/, output under public/assets/css/.
- Core-only App adapter supports the user's updated CGI constructor/run
  pattern; no invented Mojito dependency. A derived project records actual
  framework, deployment interpreter and TTerse renderer configuration.
- Stable database identity and ownership, atomic/idempotent writes, SQL
  formatting and immutable ordered migrations; no product-specific schema.
- Retain OpenCode provider/default model and checkpoint/verification workflow;
  Codex independent review by actual user instruction.

## Completed

- Generalized engineering and performance rules, canonical code examples,
  frontend/database/deployment/security and verification contracts.
- Corrected missing App.pm, script path, missing asset references and compiler
  source; added CGI-specific directives to supplied H5BP configuration.
- Updated first-party starter source to required preamble, signatures and
  function comments; tests exercise the actual bootstrap and asset contract.

## Verification

See docs/VALIDATION.md for packaging tests and limits. No live data, production
host, dependency upgrades or remote Git operations were used.

## Next task in a derived project

Define the actual mission, product name/namespace, framework/RDBMS/dependencies,
deployment host, authentication, data identity, business invariants and first
vertical slice. Update CONTEXT.md/ARCHITECTURE.md with verified choices.
Run checks with target Perl and actual host. Save concise task/objective,
changed files, tests, decisions, blockers and one next action at milestones.
