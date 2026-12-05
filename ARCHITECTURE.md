# Architecture contract

The CGI checks request metadata before loading application configuration or reading templates. See [CGI request admission](docs/CGI_REQUEST_ADMISSION.md).

## Identity and execution envelope

This is a reusable application seed, not a framework distribution. It targets
small Perl 5.26.3+ web applications on Apache CGI-compatible hosting. It must
run without long-lived workers, Node, databases or external CPAN runtime
libraries for the introductory vertical slice. It does not provide auth,
sessions, data persistence, arbitrary routing, uploads, dynamic rendering or
a production domain. Introduce those via scoped architecture decisions.

### Request lifecycle

1. Apache serves known static assets directly. Root uses DirectoryIndex;
   /status is internally rewritten to index.cgi/status with PATH_INFO.
2. index.cgi locates the repository via FindBin and creates App with explicit
   home and environment. App::run loads non-secret JSON config once and creates
   one App::Web per invocation. The environment is recorded, not an INI selector.
3. App::Web::dispatch takes a small explicit request hash (method, path,
   hx_request). It validates the method, matches an explicit route and selects
   a trusted template or error page.
4. App::Web assembles a fixed layout, SEO metadata, a CSS-mode partial and
   selected content. HTMX status bypasses the layout. No request input is
   interpolated. App::Files handles trusted file reads.
5. App::Web::emit sends the status, headers and body once (no body for HEAD).
   App::run catches dispatch/config errors before emitting headers;
   App::Web::failure uses an independent generic error page and logs only a
   generic message.
6. CGI process exits. There is no mutable cross-request state. Apache can
   serve error pages even when Perl cannot compile.

### Dependency direction

`public/index.cgi → App → App::Config / App::Web → App::Files → core I/O`

Templates and assets are views, not business-logic or access-control layers.
When domain features arrive, a route/controller should own HTTP concerns,
service own use cases, store own persistence, renderer own presentation.
Dependency direction is inward, no cyclical imports, explicit lifetimes.
The public API of each component is documented with POD and tested.
Avoid a generic framework runtime until a need and target budget justify it.

### Core-only dependencies

FindBin locates files independent of working directory, File::Spec composes
paths, JSON::PP reads configuration, Test::More and App::Prove support tests.
This deliberate bootstrap avoids unavailable CPAN modules and minimizes
deployment friction. App::Files is a small core I/O adapter; it may adopt
Path::Tiny behind the existing interface with approval. A dynamic web
feature should adopt the project's preferred proven request parser, router
and escaping template engine rather than extending this static renderer.
Where selected, Mojito and Text::Xslate TTerse with {% %} delimiters and .tx
templates follow the actual framework configuration and dispatch contract;
this seed has no bundled Mojito or Xslate and never guesses their APIs.
Protected framework code stays outside ordinary first-party edits. See
CODING_STANDARDS.md and docs/PERL_PERFORMANCE.md.

### Configuration and deployment

conf/app.json specifies the asset mode. It contains no secrets. Read once,
validate early, pass the value explicitly; no singleton or ignored overrides
are implied. Public absolute URLs assume the site occupies the domain root.
If you need a subdirectory deployment, make base path a validated setting and
update rewrite, links, assets, metadata and tests together.

CDN mode is the requested default. A production release should build using
the standalone Tailwind executable, change asset_mode to static, and serve
the generated CSS. HTMX remains version-pinned CDN with integrity metadata;
self-hosting can be an explicitly reviewed deployment choice.

### Data and errors

No runtime database connection is attempted. database/migrations is the
immutable SQL ledger. SQLite is only the working reference migration dialect;
choose a database per production project. No schema work during HTTP
requests. Error content is public and dependency-free, with local CSS and no
internal details. Use 4xx for request issues, 5xx for unexpected failures.
Only public/assets/ contains browser-accessible application assets. One authored
app.css owns shared styles and tokens; generated Tailwind CSS is separate output.
The supplied H5BP v6 Apache config is preserved with a small CGI-specific block;
review its redirects, static-cache lifetime and module availability on the host.
Cache policies distinguish HTML/HTMX from static assets. Staging starts
non-indexable; robots is not access control.

## Repository layout

See the complete [file map](docs/FILE_MAP.md). Key boundaries:

| Location | Responsibility |
| --- | --- |
| public/ | Sole DocumentRoot; CGI, web assets, static errors, discovery files |
| lib/App.pm, lib/App/ | Thin application adapter, Perl modules with single-word hierarchical namespaces |
| conf/ | Non-secret tracked config; ignored local secrets when implemented |
| database/ | Migration ledger and ignored data directory |
| templates/ | Private layout, full views, reusable fragments, page metadata |
| script/ | Local executable maintenance/verification tools and optional private Tailwind compiler input |
| t/ | Deterministic Perl tests |
| docs/ | Engineering, deployment, SEO/GEO and review guides |
| root Markdown/config | AI instructions, project choices, quality gates |

Changes to runtime assumptions, module stack, security boundaries, SQL dialect,
template syntax or public URL contracts require an explicit decision recorded
in this document and PROGRESS.md, with adjacent tests/docs updated.
