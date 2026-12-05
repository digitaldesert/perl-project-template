# Repository file map

`lib/App/RequestGuard.pm` defines the core-only CGI metadata limits. See [CGI request admission](CGI_REQUEST_ADMISSION.md) and the [pattern library](patterns/README.md).

Every file has a purpose; no generated dependencies or runtime data are
included. Root paths below are relative to the repository. Only public/
is served by the web server.

| Path | Purpose |
| --- | --- |
| .editorconfig | Shared indentation, UTF-8, and line-ending rules |
| .gitattributes | LF text and binary icon treatment |
| .gitignore | Exclude secrets, DB contents, logs, dependencies and caches |
| .perltidyrc | Project Perl formatting profile |
| .perlcriticrc | Conservative static-analysis baseline |
| AGENTS.md | Binding agent engineering contract |
| CONTEXT.md | Concise persistent project assumptions |
| ARCHITECTURE.md | Lifecycle, boundaries and dependencies |
| CODING_STANDARDS.md | Detailed Perl, data and web conventions |
| DESIGN_SYSTEM.md | UI utility and token contract |
| PROGRESS.md | Resumable milestone ledger |
| QA_CHECKLIST.md | Verification gates |
| README.md | Installation and project use |
| opencode.json | OpenCode V2 default, instructions, permissions and commands |
| cpanfile | Minimum Perl version and optional development dependencies |
| conf/app.json | Tracked nonsecret asset-mode setting |
| conf/README.md | Config loading and future secret injection contract |
| database/README.md | Database folder and migration policy |
| database/data/.gitkeep | Track an otherwise ignored empty runtime data folder |
| database/migrations/001_create_schema_migrations.sql | SQLite ledger migration |
| lib/App.pm | Thin core-only application lifecycle adapter |
| lib/App/Config.pm | JSON config validation |
| lib/App/Files.pm | Trusted core-only file reads |
| lib/App/Web.pm | Request dispatch, static layout composition and CGI output |
| public/.htaccess | Apache CGI, error, security, mime and cache settings |
| public/index.cgi | Minimal CGI front controller |
| public/robots.txt | Safe starter crawl policy |
| public/humans.txt | Truthful starter technology information |
| public/favicon.ico | Supplied favicon |
| public/icon.svg | Supplied scalable icon |
| public/icon.png | Supplied PNG icon |
| public/assets/css/app.css | Single authored stylesheet: theme tokens and shared accessible base styles |
| public/assets/js/app.js | Delegated HTMX error recovery |
| public/errors/4xx.html | Static generic client-error page |
| public/errors/404.html | Static not-found page |
| public/errors/5xx.html | Static generic service-error page |
| public/errors/500.html | Static internal-error page |
| templates/layouts/base.html | H5BP-inspired HTML5 layout and local/CDN links |
| templates/home.html | Starter landing page |
| templates/status.html | Full status view |
| templates/partials/status.html | Reusable HTMX status fragment |
| templates/partials/tailwind-cdn.html | Version-pinned browser CSS compiler |
| templates/partials/tailwind-static.html | Local compiled CSS link |
| templates/seo/home.html | Landing-page metadata |
| templates/seo/status.html | Status-page metadata |
| script/build-css | Optional standalone production CSS executable |
| script/tailwind.css | Private compiler input (no root assets/ tree) |
| script/verify.pl | Perl syntax and full test verification |
| t/00-load.t | Module load tests |
| t/01-web.t | Request dispatch, response and security tests |
| t/02-config.t | Configuration validity and failure tests |
| t/03-public.t | Public layout and private boundary checks |
| t/04-cgi.t | Real CGI child-process smoke tests |
| t/05-conventions.t | Starter preamble, namespace, asset and config regression checks |
| docs/AI_WORKFLOW.md | Free-model strategy and independent Codex handoff |
| docs/PERL_PERFORMANCE.md | Level 1/2 optimization and CGI dependency policy |
| docs/DATABASE.md | Migration, SQL and storage conventions |
| docs/DEPLOYMENT.md | Apache/shared-hosting installation and smoke tests |
| docs/FRONTEND.md | CDN, standalone compiler, HTMX and CSP approach |
| docs/SECURITY.md | Threat boundaries and extension requirements |
| docs/SEO_GEO.md | Search and generative-search templates, process and release checks |
| docs/THIRD_PARTY_NOTICES.md | H5BP and dependency provenance |
| docs/VALIDATION.md | Executed and outstanding verification |
| docs/FILE_MAP.md | This repository inventory |
| docs/examples/seo-head.html | Non-deployed example head and JSON-LD |
| docs/examples/geo-article.html | Non-deployed example answer-focused content |
| docs/examples/sitemap.xml | Non-deployed reserved-domain sitemap example |

The optional generated public/assets/css/tailwind.css is not bundled; it is
created only by script/build-css for static mode. There are intentionally
no package.json, npm lock, node_modules, framework-specific dependencies,
live config or database files.
