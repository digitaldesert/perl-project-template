# Verification and release checklist

A task is complete when agreed acceptance criteria and applicable gates pass.
Report actual versions, commands/results, blockers and skipped checks.

## Source, scope and Perl style

- [ ] Read AGENTS, CONTEXT, relevant architecture/standards/performance and progress.
- [ ] Inventory relevant first-party sources (NUL-safe Git paths plus ignored
      first-party files; classify extensionless tools and exclusions).
      Don't compile unknown files: perl -c runs BEGIN/use.
- [ ] Preserve user edits, protected lib/Mojito* (if present), vendor/generated,
      external code, fixtures and live data. Review focused complete diff.
- [ ] Preamble uses 5.26.3, warnings, signatures, only signature-warning exception.
      New/modified functions use target-compatible signatures; check caller
      arity/aliasing and return context. No later experimental syntax.
- [ ] Single-word/case-sensitive namespace/path correspondence; no duplicate
      module or invented parent. Authorized rename verified for route,
      template, dynamic dispatch, public interface and external consumers.
- [ ] Meaningful module purpose/POD and adjacent function comments, including
      private helpers/callbacks/tests. Preserve payload, encoding and literals.
- [ ] Exact .perltidyrc; record perltidy --version; format only explicit
      first-party Perl. Check with perltidy -pro=.perltidyrc -st FILE piped to
      diff -u FILE -. No formatter backups or unrelated formatting.
- [ ] Apply Level 1 performance and relevant Level 2 practices per
      docs/PERL_PERFORMANCE.md. Check equivalence, startup, module ABI/host
      availability, query/memory/latency evidence for claimed speedups.
      No deeper manual tuning or unapproved production dependency.
- [ ] Run `perl script/verify.pl` and `prove -Ilib -lr t`, focused syntax
      checks and appropriate Perl::Critic review. Do not weaken tests or
      override the target signature rule to satisfy a critic.
- [ ] Run actual Perl 5.26.3 and a newer supported interpreter when available.
      Verify CGI shebang/executable mode and distinguish local from host Perl.
- [ ] Add deterministic tests for valid/invalid, absent/zero/empty, boundary,
      failure, signature/caller and applicable security paths.

## Web, security and data

- [ ] Thin CGI/controller, approved renderer, pure domain rules, request-local
      state; no new dependency, shell interpolation, unsafe raw output or
      dynamic path/dispatch from untrusted input.
- [ ] Sole public/ DocumentRoot, all public assets in public/assets/, one
      authored app.css and app.js, four-space HTML/TTerse/CSS, no extra roots,
      no generic HTML formatting of template controls.
- [ ] Test real Apache/LiteSpeed HTTPS root, status/CGI rewrite, GET/HEAD/405/404,
      disabled indexes, private file denial, active H5BP redirects, safe host
      allowlist, real headers, asset-cache lifetime and error pages.
- [ ] Test CDN/CSP and browser HTMX swaps/no-JS navigation; accessibility,
      form bindings, keyboard, narrow screens, actual layout and branding.
- [ ] Verify authentication and owner isolation, CSRF for every mutation,
      safe session tokens/cookies, private uploads, generic errors and
      indexing/cache restrictions as applicable; robots is not authorization.
- [ ] Verify stable identity, uniqueness, collision handling, legitimate
      repeats/idempotency, owner filters, version checks, audit/archival,
      bind parameters, transaction rollback and exact units where relevant.
- [ ] Validate new ordered SQL migration, correct predecessor, comments,
      style, disposable DB upgrade and recovery; don't modify applied SQL
      without explicit formatting-only approval/equivalence. No live migration.
- [ ] Keep secret config, DB, sessions and data out of Git, tools and public/.

## Release and context update

- [ ] Run production static Tailwind compilation if selected; no Node/npm.
      Verify pinned CDN dependencies/SRI/CSP and correct asset links.
- [ ] Confirm target host interpreter, CGI/AllowOverride/mods, host/HTTPS
      redirects, private runtime permissions, config/environment, actual
      migration process, backup and restore. Never deploy development errors.
- [ ] SEO/GEO metadata, canonical URLs, true sitemap, robots and indexable
      route policy verified; retain staging restrictions until approved.
- [ ] Update CONTEXT/architecture only for real changes; PROGRESS at milestone.
- [ ] Independent Codex review for substantial/security changes; don't claim
      it occurred unless performed. Use docs/AI_WORKFLOW.md.
- [ ] Report changed files, inventory/exclusions if applicable, tool versions,
      exceptions, exact test counts, remaining debt and unverified checks.
      No commits, push, deployment or destructive work without authorization.
