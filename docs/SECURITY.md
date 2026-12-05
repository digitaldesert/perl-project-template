# Security baseline

The active starter limits and remaining hosting checks are documented in [CGI request admission](CGI_REQUEST_ADMISSION.md).

The template protects an introductory read-only app; it does not claim
production-grade authentication, data storage or a completed threat model.
Apply new controls before introducing their associated capabilities.

| Boundary | Starter default | Required when extending |
| --- | --- | --- |
| DocumentRoot | public/ only, hidden-path/file deny, no indexes | Verify real host, private storage, no executable uploads |
| Request | Fixed GET/HEAD routes; no input interpolation | Parser and size limits, typed validation, allowlisted dispatch |
| Response | One emitter, generic 4xx/5xx, CSP/no-store | Context-aware escaping, cookie/header validation, safe JSON |
| HTMX | Same-origin, eval/script swap disabled, no history cache | CSRF and authorization per mutation; safe fragments |
| Data | No DB connection; isolated reference migration | DBI bindings, transactions, least privilege, restore tests |
| Config | Non-secret tracked JSON, fail closed | Explicit secret injection, rotation and access management |
| AI | Local rules, model provider policy, ignored secret paths | Confirm privacy, separate sanitized worktree, scoped access |

Use HTTPS everywhere for live data. The supplied H5BP configuration contains
active HTTPS/non-www redirects based on HTTP_HOST; restrict accepted hosts and
verify proxy/TLS and ACME behavior before use. Test static cache lifetimes,
CGI headers and host filesystem boundaries separately. Prefer a strict CSP, allowlist
precise script origins and SRI/hash/nonce as appropriate. The Tailwind
browser compiler requires development-only inline styles; use static CSS
to remove the exception. HTMX remains external unless you self-host
the version and license. Do not permit unsafe-eval, inline executable
script, untrusted script tags, or dynamic templates bypassing escaping.
Check real Content-Type, nosniff, Referrer-Policy, frame and CSP headers
in staging.

Before auth, create a reviewed session model, authorization matrix,
CSRF defense, session regeneration/expiration, secure cookie policy,
and use a maintained password-hashing library with suitable Argon2id or
other approved algorithm. Do not implement cryptography yourself.
Protect state-changing methods (including HTMX), rate-limit and test
negative paths. For uploads, validate content and size, generate server
filenames, keep outside public/, check authorization, serve safely.
Resolve the authenticated user server-side and include ownership constraints in
every tenant-sensitive read/write, including private image and HTMX routes.
Use a vetted CSPRNG for tokens, never rand; CSRF applies even to logout.
Handle secrets with explicit injection, not tracked config or public files.
Do not commit private INI, database, session, upload or log contents.

Do not rely on robots.txt, CSS hiding, HTMX header, client JS or .gitignore
as authorization. Do not log query strings or bodies containing secrets.
Never pass raw request values to shell, eval, file paths, SQL or headers.
Use list-form system and safe I/O, handle symlinks/path traversal explicitly,
and keep temporary files private. For user-supplied data adopt the
approved template engine; no custom escaping engine.

OpenCode permissions do not constitute a security sandbox: shell, grep,
plugins, preexisting global instructions and higher-priority configuration
may have different access. Never put production secrets in a checkout
opened to an unauthorized model.
