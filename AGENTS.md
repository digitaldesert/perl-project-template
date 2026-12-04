# Project agent contract

Applies to every human and AI contributor (OpenCode, Codex and other agents).
Treat this as the binding engineering contract, not a suggestion. Follow the
user's explicit task first; surface conflicting requirements rather than
silently redesigning the project.

## Start here

- The minimum runtime is **Perl 5.26.3**, not the developer workstation's Perl.
- Read `CONTEXT.md` and `PROGRESS.md` before substantive work. Read
  `ARCHITECTURE.md` and the relevant section of `CODING_STANDARDS.md` before
  changing their domains. Inspect nearby code/tests before designing.
- Use `git status --short` and a focused diff. Preserve unrelated user changes.
- For a nontrivial task state objective, scope, acceptance criteria, affected
  files and implementation order. Make one coherent vertical slice at a time.
- Modify only what the task needs. No surprise dependencies, renames,
  architecture changes, mass formatting, scope expansion or speculative features.
- Ask only for material product decisions or irreversible operations; resolve
  small local choices using existing conventions.

## Non-negotiable Perl rules

- Each module starts with `package App::Domain::Role;`, then
  `use 5.026003; use strict; use warnings;` on separate lines. Scripts and tests
  use the same pragmas without a package. Each module ends in `1;` plus POD.
- Package paths match namespace exactly (e.g. App::Auth::Routes maps to
  lib/App/Auth/Routes.pm). PascalCase namespace segments, snake_case methods
  and variables, uppercase named constants. Four spaces; no tabs; 100 columns
  target. Use the project .perltidyrc rather than personal formatting styles.
- No signatures, postfix deref syntax beyond what 5.26 supports, experimental
  features, smartmatch, or post-5.26 core APIs. Check module minimum versions.
- Prefer straightforward lexical variables, small subroutines, explicit
  arguments and returns, clear error contracts, core or small proven modules.
  Use one OO convention (ordinary constructor and lexical hashref) until a
  project architecture decision changes it. Do not mix Moo, Moose, Class::Tiny
  and other systems casually.
- Prefer Path::Tiny for new application file operations if approved and
  available; existing App::Files is a documented core-only bootstrap exception.
  Three-argument open with lexical handles, no shell interpolation.
- Business rules belong under lib/, not CGI entrypoints, HTML, JS or SQL
  construction. Keep input, service, persistence and rendering concerns apart.
- No production secrets, real customer data or private code in logs, fixtures,
  prompts, Git, public/ or unapproved AI services.

## Web and data rules

- Only `public/` is DocumentRoot. Keep lib, conf, templates, database,
  scripts, docs, tests, and Git outside. Do not put uploads beside executables.
- Apache/LiteSpeed CGI is the reference: request-local state, minimal startup,
  static assets bypass Perl. Parse each request once; one response emitter.
  Use explicit route allowlists, no user-controlled module/file dispatch.
- HTML-first, HTMX progressive enhancement, vanilla JS in
  public/assets/js/app.js, Tailwind utilities, shared CSS tokens in theme.css.
  No Node/npm requirement, no React/Vue/jQuery, no inline JS/event handlers.
  CDN mode is an explicitly requested development option; production uses
  compiled static Tailwind through the standalone CLI without Node.
- Dynamic templates must escape untrusted values by context using an approved
  template engine (Text::Xslate is preferred where compatible). No raw injection,
  string-built HTML with untrusted values, JavaScript eval or unsafe innerHTML.
  Starter layout slots are trusted static files only, not a general engine.
- On mutation endpoints require server-side auth/authorization where relevant,
  CSRF, typed input validation, method checks and consistent error responses.
  Use parameterized DBI queries; migrations immutable, numbered, transactional
  where possible, run separately from requests. Never apply against production
  without explicit approval and recovery plan.
- Use semantic HTML, keyboard UX, accessible labels and focus, server-rendered
  meaningful content, per-page metadata, real status codes and canonical URLs.

## Work, verify, checkpoint

1. Read only relevant files and documentation. Use targeted search, not whole
   repository dumps. Keep routine tasks in the current model/session.
2. Implement the requested scope completely, including tests and applicable
   documentation. No TODO placeholders, invented APIs, partial implementations
   or suppressed test failures.
3. Run `perl scripts/verify.pl`; run perltidy on touched Perl files and relevant
   security, browser, migration checks. On a real project run the suite on
   Perl 5.26.3 as well as a supported newer Perl. Report tests actually run.
4. Review the diff: regressions, boundaries, compatibility, error paths,
   accessibility, dependencies, secrets and deployability. Use
   `QA_CHECKLIST.md` as the release gate.
5. Update `PROGRESS.md` at a meaningful milestone or before switching models.
   Keep it short enough to reload instead of replaying the conversation.
6. For high-risk changes, record a compact independent Codex review brief
   (see docs/AI_WORKFLOW.md). Do not claim independent review unless performed.

Never push, deploy, delete unrelated files, overwrite user changes, or run
destructive commands without permission. If blocked, preserve completed work,
record the exact blocker, and distinguish verified facts from assumptions.
