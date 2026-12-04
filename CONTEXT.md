# Persistent project context

Living technical map, not another rules file. Read AGENTS.md and inspect
actual source before editing; update this file only when verified project
facts or critical product, deployment, schema or URL contracts change.

- Identity: generic reusable Perl CGI starter; application namespace App.
  Core-only App.pm is the lifecycle adapter, not Mojito. No product-specific
  business workflow, authentication, sessions or live database yet.
- Runtime floor: Perl 5.26.3; fresh-process Apache 2.4/LiteSpeed-compatible CGI,
  site at domain root, Linux shared hosting and Unix/macOS development.
  Portable checked-in public/index.cgi shebang; derived projects record their
  exact host interpreter (e.g. /usr/bin/perlml if mandated) and environment.
- Current request path: public/index.cgi → App::new/run → App::Config and
  App::Web → App::Files → one response. GET/HEAD / and /status; explicit HX
  request receives a status fragment. Other methods return 405.
- Configuration: private tracked conf/app.json has non-secret asset_mode;
  App records explicit environment label, not separate INI config. No hidden
  local overrides. Database migration 001 is optional SQLite example only.
- Directory contract: lib/App.pm and lib/App/, conf/, database/migrations/,
  templates/, script/, t/, docs/ outside the sole public/ DocumentRoot.
  All public assets under public/assets/; no root assets directory.
- Frontend: supplied H5BP Apache v6 config plus CGI adapter; HTML5 static
  private templates, Tailwind browser CDN, HTMX CDN, single authored app.css
  with theme variables and app.js. No Node/npm. Optional standalone compiler
  input script/tailwind.css produces public/assets/css/tailwind.css.
- Derived dynamic application preference (not installed here): actual approved
  framework and Text::Xslate TTerse .tx, {% %} if configured, shared layouts,
  real route/dispatch behavior. Do not infer Mojito APIs or edit its internals.
- Starter remains read-only and intentionally non-indexable. Real privacy
  requires access control; stage/host checks and release approval before launch.
- Binding rules: AGENTS.md; Perl signatures/formatting/naming/comments/SQL/web
  examples: CODING_STANDARDS.md; CGI performance: docs/PERL_PERFORMANCE.md;
  architecture: ARCHITECTURE.md; progress: PROGRESS.md; QA: QA_CHECKLIST.md.
- OpenCode V2 project defaults retained (Flint free, OpenCode provider only);
  use scoped work, /checkpoint, /resume, /verify and /handoff; independent
  Codex review separately. Protect live secrets and data.
- Verification: `perl script/verify.pl` on trusted source; see docs/VALIDATION.md.

When creating a real project, record its mission/non-goals, namespace,
approved dependency stack, actual CGI name/shebang/environment, routing,
template syntax, database dialect/ownership/entity identity and migration
process, security/access policy, brand/design, business invariants and
verified test baseline. Do not import another project's business rules.
