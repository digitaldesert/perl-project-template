# Pattern-by-pattern review — revision 2.0

Reviewed 2026-12-04. Scope: every one of the 18 Markdown documents in the
supplied `perl-project-patterns.zip`. The original template v3 repository,
root standards and formatter profile were not supplied. This revision
preserves the starter contracts described in the original documents without
claiming to independently verify those contracts against application code.

## Findings and enhancements

| Original document | Review and revision |
| --- | --- |
| README | Retained selective loading and optional feature boundaries; added decision order, new patterns and literature map. |
| PERL_FUNCTIONS | Explicit context, aliasing, scalar-copy versus reference ownership, return shapes, early exit, regex captures and special callback protocol. |
| PERL_OBJECTS | Sample constructor previously defaulted explicit undef and silently collapsed duplicate options; now distinguishes omission, rejects duplicates and bounds counter increment. Added ownership and composition guidance. Example API now rejects inputs that were previously accepted. |
| INPUT_VALIDATION | Single-line title previously allowed Unicode line/paragraph separators. Rejects these and controls; clarifies numeric limits, duplicate fields, normalization and identity collisions. |
| SERVICES | Kept integer-cents example; documented intermediate overflow, allocation invariants, error-result transaction contract and side effects. |
| CONTROLLERS | Preserved described App::Web starter contract; added bounded CGI body parsing, HEAD/204/304, header safety and fixed dispatch. |
| ERROR_HANDLING | Retained eval success sentinel; localized exception variable and clarified preservation of primary failures and no second CGI header block. |
| FILES_AND_ENCODING | Reader now reads at most one byte beyond cap (previously a full chunk could cross it); documented strict byte/text boundaries, safe temp files and filesystem limitations. |
| DATABASE_STORES | Store rejects unknown trusted constructor options; replaced misleadingly reusable transaction fragment with driver-specific transaction/quarantine contract. Added physical transaction state, commit ambiguity, safe concurrency, scoped uniqueness and SQL version gates. |
| MIGRATIONS | Preserved sample migration and ledger convention; added atomic serialized preflight, rollback, engine version, type affinity, backup and integrity/foreign-key checks. |
| SECURITY | Added fixed dispatch, trust and taint limits, safe subprocesses, upload/archive boundaries and unsupported-runtime caveat. |
| TEMPLATES_AND_SEO | Added view-model ownership, context-specific encoding, renderer version and private caching policy. |
| HTMX_INTERACTIONS | Added focus, swap shape, stale response and idempotency contracts; retained pinned-version caveat and narrow optional 422 handler. |
| FRONTEND | Added thin-client performance, delegated event handling and generated-vs-authored CSS guidance. |
| TESTING | Expanded standalone suite from 18 visible assertions in the supplied example to 55 executed assertions; added property and compatibility guidance. |
| CGI_PERFORMANCE | Added explicit algorithmic cost and startup/runtime decision table, XS neutrality and reproducible fresh-process measurement protocol. No Level 3 automated tuning. |
| AI_HANDOFF | Added evidence classifications, non-directory-bound Perl discovery, reproducible evidence and semantic review of changes. |
| VALIDATION | Replaced prior validation report with revision-specific executed checks and clearly separated historical claims from new evidence. |

## New focused documents

- `PERL_COMPATIBILITY.md`: target feature bundle, signatures, module/core/XS
  availability and host verification.
- `PERL_DATA_STRUCTURES.md`: complexity-aware lookup, deduplication, grouping,
  deterministic sorting and reference ownership, with tested examples.
- `PERL_REGEX.md`: bounded matching, ASCII/Unicode distinctions, literal
  operations and backtracking-aware design, with tested examples.
- `REFERENCES.md`: publication and primary technical source map, with evidence
  hierarchy and limits on full-text access.
- `REVIEW.md`: this review ledger.

## Adoption decisions and unresolved items

- Adopted the existing project preference to disable the switch feature in
  examples with signatures. The actual root standards must still be checked.
- Retained the existing namespace, HTML formatting, single authored CSS file,
  core-only default and optional features. No dependency was installed or
  added to the project. No source code outside docs/patterns was changed.
- The updated counter is illustrative, not a breaking change to a real app.
  If copied into a project already using the earlier example, assess caller
  behavior first. Transaction helper removal is intentional: do not replace
  a tested existing manager with the generic contract alone.
- The older book editions predate modern signatures or web libraries. Their
  principles inform the patterns; target-version Perldoc and actual installed
  versions establish compatibility. Full commercial texts were not available;
  do not treat literature pointers as exact quotations or exhaustive book audits.
- The package is larger because it now includes edge cases and sources; read
  only the relevant documents to minimize AI context and token use.
- No end-to-end CGI timing or target-host test was performed. Consult
  [VALIDATION](VALIDATION.md) for actual checks and required follow-up.

## Revision 3 extension

Added 7 CGI-first patterns (CGI_FIRST, CGI_BOOTSTRAP, PERL_DEPENDENCIES, CGI_CACHING, CGI_CONCURRENCY, CGI_RESOURCE_BUDGETS, CGI_BENCHMARKING) and 4 security patterns (CGI_SECURITY, CGI_REQUEST_LIMITS, CGI_ABUSE_PREVENTION, CGI_HOST_HARDENING). Added tested bounded-body guard reference and integration snippets. No actual application archive was available, so root files remain unchanged; proposed thresholds need project/host tuning. See VALIDATION for current test evidence.
