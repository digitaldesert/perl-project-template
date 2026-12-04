# Template v2 validation record

This package was regenerated from the user's updated template archive and
generalized engineering instructions. The supplied .perltidyrc, .perlcriticrc,
.gitattributes, icon assets, migration SQL and OpenCode model/provider
choices were retained. macOS ZIP metadata and .DS_Store were excluded.
The generic startup adapter and related references were repaired to keep
the sample application executable; no real framework or external runtime
dependency was added.

## Executed checks

- Baseline before repair: `perl script/verify.pl` failed because the script
  still searched scripts/ and public/index.cgi referenced missing App.pm.
  Missing theme/icon links and deleted compiler source were also identified.
- `perl script/verify.pl` after repair: **12 first-party Perl files compiled,
  6 test files, 104 assertions passed** with Perl 5.40.1 on Linux.
  Compilation included App.pm, App::Config, App::Files, App::Web, index.cgi,
  script/verify.pl and six .t files. The known scaffold contains no
  protected framework or other extensionless Perl files; shell and CSS
  tooling, assets and fixtures are not compiled as Perl. Trusted CGI child
  process tests cover 200/404/405, HEAD, HTMX and header/body boundaries.
- New conventions tests cover required preambles, exact package/path,
  module return, executable modes, one authored stylesheet, absent root
  assets tree, compiler input and OpenCode verify path, CGI directives and
  valid/invalid environment label. They are scaffold contract tests, not
  a full general-purpose Perl parser or compatibility analyzer.
- `sh -n script/build-css` and JavaScript syntax check using the available
  local interpreter passed. This is not a Node.js runtime requirement.
- Parsed JSON configuration files, SVG and example sitemap XML; verified all
  local Markdown links, starter asset references (generated static CSS
  intentionally not bundled), and exact file map coverage.
- Applied supplied reference SQLite migration in a disposable in-memory DB;
  checked ledger row and duplicate execution fails with row preserved.
- Archive integrity and extracted checkout verification (including hidden
  project configs, executable modes and Git staging/ignore rules) passed.
  No user records, live databases, credentials or macOS metadata included.

## Outstanding target and host checks

- Actual Perl **5.26.3** was not available. Syntax was reviewed against
  the target's signature forms and the supplied preamble policy; the
  declarations require 5.26.3. This is not proof of 5.26.3 execution.
  Run the full suite using the actual deployment interpreter or local
  perlbrew 5.26.3; prefer a supported newer Perl on the host when possible.
- Perl::Tidy and Perl::Critic are not installed here. The exact supplied
  formatter profile remains unchanged. Formatting and critic checks were
  not run; run them with signature-compatible development tooling.
- Apache/LiteSpeed is unavailable here: the user's H5BP v6.0.0 .htaccess was
  retained with an appended CGI/error/private-file block, now including
  canonical index.cgi redirects, generic pretty URLs, .pl/.plx/.cgi
  handling and static namespace exclusions (not HTTP-runtime validated). Check module and override support, HTTPS/non-www redirects,
  trusted Host values, ACME/proxy behavior, failing CGI, cache expiry and
  actual HTTP headers on the intended host.
- Tailwind standalone compiler, real browser CDN/SRI/CSP/HTMX behavior,
  accessibility and visual checks, and installed OpenCode V2 client/schema/
  model availability were not tested. No Node/npm is required by the app.
- No production migration, installation, deployment or independent Codex
  review was performed. No speedup or host compatibility is claimed merely
  from the Level 1/2 policy and simple code examples.

See QA_CHECKLIST.md for the release gate; all real projects must add
domain-specific, security, data and integration tests.
