# Verification and release checklist

A task is done when its agreed scope is delivered and the applicable checks
pass. Always report the actual results and distinguish skipped checks.

## Each code change

- [ ] Review task acceptance criteria and affected architecture contracts.
- [ ] Confirm no unrelated changes with `git status --short` and focused diff.
- [ ] Confirm module names, paths, strict/warnings, 5.26.3 syntax and POD.
- [ ] Run `perl scripts/verify.pl` (compiles all Perl source, runs prove -lr t).
- [ ] Run the suite on actual Perl 5.26.3 and a newer supported interpreter.
- [ ] Format changed Perl with `perltidy -b -bext=/ -pro=.perltidyrc FILE`.
- [ ] Run `perlcritic --profile .perlcriticrc lib public/index.cgi scripts t`
      on an installation with the development dependencies.
- [ ] Add passing tests for valid, invalid, empty, boundary and failure cases
      affected by change; do not count syntactic success as behavioral testing.
- [ ] Review effective permissions, untrusted input, escaping, secrets, auth,
      CSRF, DB bind parameters, paths, safe failure and logging as relevant.
- [ ] Verify dependency and config changes are declared and intentional.
- [ ] Update root PROGRESS.md and affected documentation.

## Web changes

- [ ] Test real Apache CGI root and /status, direct index.cgi/status, GET/HEAD,
      405 and unknown 404. No directory listing or private path exposure.
- [ ] Test CDN load and CSP in browser devtools; confirm no unsafe eval/scripts.
- [ ] Test HTMX fragment, target update, normal navigation with JS disabled,
      failed request/retry, keyboard and small screen, focus and contrast.
- [ ] Confirm correct status, content type, cache and Vary headers.
- [ ] Verify error pages remain usable even if CGI/JS/CDN fails.
- [ ] Ensure SEO/GEO content is truthful, semantic, accessible and
      server-rendered; keep staging unindexed.

## Release / deployment

- [ ] Back up and review migration plan; verify against disposable database,
      never auto-migrate per request; document restore/rollback.
- [ ] Build static Tailwind with standalone CLI and set asset_mode=static;
      confirm no compiler or Node is needed on host. Review pinned CDN
      dependencies/SRI and browser CSP (or approve reviewed exception).
- [ ] Check host interpreter shebang, installed modules, executable modes,
      DocumentRoot, AllowOverride, required mods, HTTPS, log permissions.
- [ ] Confirm unauthenticated private URLs cannot serve sensitive files.
- [ ] Review staging vs public indexing, canonical URLs and true sitemap;
      do not inadvertently index logins, errors or private routes.
- [ ] Independent Codex review on security-sensitive or substantial diffs.
- [ ] Record exact test results, environment, blockers and rollback approach.
- [ ] Obtain authorization before pushing, deploying or migrating production.
