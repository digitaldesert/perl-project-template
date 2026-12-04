# Persistent project context

- Project: reusable Perl CGI web application starter; generic namespace App.
- Runtime floor: Perl 5.26.3; target Apache 2.4/shared hosting, one CGI process
  per request, Linux deployment and local Unix development.
- Application contract: GET/HEAD / and /status. Ordinary requests receive
  complete HTML; HTMX /status receives a fragment; other methods return 405.
- Core-only bootstrap; approved future CPAN choices are project decisions.
- Source layout: lib/App, conf, templates, database/migrations, scripts, t,
  docs. Only public/ is served. Root-mounted site by default.
- UI: HTML5 Boilerplate principles, Tailwind 4 browser CDN in development,
  HTMX 2 CDN, local theme.css/app.css/app.js. No Node installation. Optional
  standalone Tailwind CSS compilation for production.
- Initial state is intentionally non-indexable and read-only. No authentication,
  database connection, sessions, external services or business domain yet.
- OpenCode V2: Flint 40B Free default, OpenCode provider only, no speculative
  fallback. Save quota via scoped work and durable checkpoints; Codex reviews
  important diffs independently.
- Binding rules: AGENTS.md; architecture: ARCHITECTURE.md; coding details:
  CODING_STANDARDS.md; handoff: PROGRESS.md; quality gate: QA_CHECKLIST.md.
- Verification: `perl scripts/verify.pl`. No build required for CDN mode.
