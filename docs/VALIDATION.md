# Template validation record

The packaging environment provides Perl 5.40.1. The runtime floor is
5.26.3, enforced by version declarations and conservative syntax; the actual
5.26.3 interpreter was not available. Prefer a supported newer Perl in
production when hosting permits it.

## Executed checks

- `perl scripts/verify.pl`: compiled all 10 Perl modules, scripts and
  test files; 5 test files, 67 assertions passed. Includes actual child
  CGI process, status codes, header/body boundary, HEAD, ordinary and HTMX
  navigation, fixed path handling, safe error responses and config failures.
- JavaScript syntax checked with the available interpreter; shell syntax
  checked with `sh -n scripts/build-css`. This is a packaging check, not
  a Node dependency for the project.
- Parsed both JSON configuration files; inspected OpenCode V2 keys against
  official configuration, command, formatter, permission and policy docs.
- Applied the SQLite reference migration to a disposable in-memory database;
  verified exactly one ledger row, and verified duplicate execution fails
  without changing the committed row.
- Parsed SVG and example sitemap XML; checked ICO header and file type;
  verified local executable modes and absence of a Node manifest or
  node_modules. No symlinks or production data included.

## Required environment-specific checks

These checks were **not executed** because the needed runtime, tooling or
network/host access was unavailable:

- Actual Perl 5.26.3 test execution. Run the full suite with the deployed
  interpreter, not just the newer system Perl.
- Apache/LiteSpeed .htaccess and mod_cgi/mod_rewrite/PATH_INFO behavior on
  the target host; test real HTTP/security headers and error pages.
- Browser CDN retrieval, SRI, HTMX swaps, CSP, keyboard/mobile interaction,
  accessibility and compiled Tailwind production CSS. The CDN URLs and HTMX
  integrity value were selected from official docs; bytes were not downloaded.
- Perl::Tidy and Perl::Critic execution (not installed here).
- Running OpenCode itself or applying its full remote JSON schema against
  the installed binary; JSON syntax and documented V2 field shapes checked.
  Live model availability, privacy terms and quota are not guaranteed.

See QA_CHECKLIST.md for the release gate. This is a reusable starter,
not a production-certified application or independent Codex review.
