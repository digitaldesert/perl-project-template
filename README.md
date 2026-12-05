# Perl project template

A Git-ready starting point for Perl 5.26.3+ CGI web applications. Designed
for predictable code from both people and coding agents, low shared-hosting
startup overhead, server-rendered HTML, Tailwind CSS and HTMX.

**No Node.js, npm, external Perl runtime dependencies or database server
are required for the starter.** Tailwind and HTMX load from pinned CDN URLs.
The sample app is deliberately read-only and non-indexable. The core-only
App bootstrap is not Mojito; install a real framework only by project decision.

## Quick start

1. Extract this directory and make it your repository root. Keep every
   dotfile; they contain project-specific formatting and OpenCode rules.
2. Confirm Perl 5.26.3 or later (use the host's actual executable):

   ```sh
   perl -v
   perl script/verify.pl
   ```

3. Exercise the CGI without a web server:

   ```sh
   REQUEST_METHOD=GET PATH_INFO=/ perl public/index.cgi
   REQUEST_METHOD=GET PATH_INFO=/status HTTP_HX_REQUEST=true perl public/index.cgi
   ```

   Expected: HTTP 200 CGI headers and full HTML for the first command;
   a short HTML fragment for the second.

4. For browser use, configure Apache 2.4.57+ or a compatible CGI host with
   DocumentRoot pointing to the absolute `public/` directory. Make the
   CGI executable and visit the configured site. See [deployment](docs/DEPLOYMENT.md).
   Root and /status are the working reference routes. Other pretty URLs are
   dispatched through index.cgi; GET/HEAD requests explicitly containing
   /index.cgi redirect to the equivalent clean URL. Static resources bypass
   Perl, and trusted .pl, .plx and .cgi scripts are executable as CGI.

   ```sh
   chmod 755 public/index.cgi script/verify.pl script/build-css
   ```

5. Optional local development tooling (requires CPAN access and cpanminus):

   ```sh
   cpanm --with-develop --installdeps .
   perltidy -b -bext=/ -pro=.perltidyrc lib/App/Web.pm
   perlcritic --profile .perlcriticrc lib public/index.cgi script t
   ```

   The formatter and critic are development tools, not production runtime
   dependencies. If you use perlbrew, activate the intended interpreter before
   installing modules or testing. Use the same target Perl on the host; verify
   `perl -v` rather than trusting PATH.

## Front end

`templates/layouts/base.html` contains the common HTML5 Boilerplate-inspired
layout and the pinned HTMX CDN reference. It loads the selected Tailwind partial,
local `public/assets/css/app.css` (theme tokens and shared rules) and
`public/assets/js/app.js`.
The default `conf/app.json` selects CDN mode. The demo status link works with
HTMX and falls back to normal navigation with JavaScript disabled.

Tailwind's browser CDN is a development convenience, not its recommended
production delivery mechanism. For production use the standalone Tailwind
CLI (no Node/npm) to generate local static CSS:

```sh
./script/build-css
```

Then set `"asset_mode": "static"` in `conf/app.json` and verify/deploy the
compiled CSS. See [frontend](docs/FRONTEND.md) for details and dependency
security. HTMX remains CDN-pinned unless you choose to self-host it.

## Project instructions

| File | Use |
| --- | --- |
| AGENTS.md | Binding rules for coding agents and people |
| CONTEXT.md | Short always-relevant facts about your project |
| ARCHITECTURE.md | Architecture and dependencies contract |
| CODING_STANDARDS.md | Exact Perl 5.26.3 signatures, namespace, comments, SQL and web conventions |
| docs/PERL_PERFORMANCE.md | Mandatory Level 1, conditional Level 2 and fresh-process CGI dependency/XS policy |
| DESIGN_SYSTEM.md | Tailwind theme and UI rules |
| PROGRESS.md | Durable checkpoint when tasks or models change |
| QA_CHECKLIST.md | Verification and release gates |
| opencode.json | Project OpenCode V2 settings, permissions and commands |

Open OpenCode at the repo root. Its default is `opencode/flint-40b-free`;
the project uses the OpenCode provider only. Confirm current free model
availability and data policy before sending source. Rate limits are provider
controlled; the config does not promise automatic failover. Use /checkpoint,
/resume, /verify and /handoff. Use Codex separately for independent review.
Read [AI workflow](docs/AI_WORKFLOW.md) before substantial coding work.

## Database, search and security

- [Database](docs/DATABASE.md): numbered SQLite reference migration, safe
  migration convention, no runtime database connection.
- [SEO and GEO](docs/SEO_GEO.md): per-page metadata, canonical strategy,
  structured data, robots, sitemap, generative search content and launch gate.
- [Security](docs/SECURITY.md): threat model, CGI/HTMX, secrets and safe defaults.
- [Deployment](docs/DEPLOYMENT.md): Apache/LiteSpeed, shared hosting, CGI
  interpreter, staged smoke tests and safe rollback.
- [File map](docs/FILE_MAP.md): every tracked file and purpose.
- [Validation](docs/VALIDATION.md): checks actually completed and outstanding.

## Use as a Git template

After your initial checks, initialize Git (or copy the files into an empty
repository), including the dotfiles:

```sh
git init
git add .
git status --short
git diff --cached --stat
git commit -m "Initialize Perl CGI project template"
```

Create an empty remote and configure/push it yourself when ready. For a GitHub
template repository, mark it as a template in the repository's settings.
For a derived app, rename App if appropriate, record the actual mission,
domain, host, data model and product decisions in CONTEXT.md and
ARCHITECTURE.md, and update README. Record the chosen renderer, framework, database ownership,
authentication/security model, actual migration command and deployment
shebang. The starter is not a finished product.

The project owner chooses the license for their own work. See
[third-party notices](docs/THIRD_PARTY_NOTICES.md) for H5BP attribution and
dependency documentation. Do not expose the repository root as a web directory.

## CGI request protection

The starter stays read-only: GET/HEAD accept no body, and ordinary POST
(including HTMX POST) remains unsupported. The front controller validates
CGI request metadata before opening configuration or rendering templates.
Apache is configured with a 1 MiB ceiling; check that the actual hosting
plan permits the directive and applies it on CGI requests. See
[request admission and deployment checks](docs/CGI_REQUEST_ADMISSION.md)
and the [engineering patterns](docs/patterns/README.md).
