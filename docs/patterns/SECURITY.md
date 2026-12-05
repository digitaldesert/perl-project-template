# Security patterns for dynamic applications

OPTIONAL controls, mandatory when the associated feature is introduced.
The core-only starter does not ship authentication, CSRF, sessions, uploads
or a trusted dynamic renderer. Do not claim that it does.

## Mutation contract

Use a real approved session/authentication component and the project's CSRF
mechanism. Verify the actual library API. The following is an implementation
sequence, not executable framework code:

```text
1. Match an allowlisted route and HTTP method.
2. Enforce request size, content type, parsing and encoding limits.
3. Resolve authenticated identity from trusted server session.
4. Validate CSRF using approved token verification and session binding.
5. Authorize the specific operation and target, including owner scope.
6. Validate fields; call domain/service and store with trusted identity.
7. Commit atomic writes; return safe full-page or fragment response.
```

Never mutate via GET. CSRF covers every state-changing method including logout,
HTMX and ordinary forms. A hidden token field travels with a normal form and
HTMX submission; token generation and verification belong to the established
security layer, not app.js. Do not implement randomness with rand, homemade
crypto, or password hashing with a generic digest. Use vetted maintained
libraries, verify shared-host support and require authorization for dependencies.

Session policy: secure HTTPS-only cookies in production, HttpOnly, deliberate
SameSite and path scope, regenerate identity/session on login and privilege
change, expire and invalidate server-side. Never accept a session ID in a URL.
Apply rate limits and generic authentication failure messages. No raw secrets
or tokens in logs, HTML metadata or error reports.

## Boundary contracts

| Boundary | Required implementation |
| --- | --- |
| HTTP document root | public/ only; real-host verification |
| Static assets | no CGI execution, no private or uploaded content |
| Templates | context-aware escaping; no untrusted raw markup |
| SQL | bound values, allowlisted identifiers, per-operation ownership |
| File uploads | bounded bytes/type/content, server filenames, private storage |
| Private download | authenticated owner check; safe Content-Type and disposition |
| Redirect/header | fixed or validated local destination, no CR/LF input |
| Cache | no-store for sensitive pages/fragments, Vary when needed |
| Configuration | ignored private data, least privilege, explicit secret injection |
| CDN/CSP | pinned audited resources, SRI where supported, no unsafe-eval |

Keep static error pages independent of CGI. Restrict accepted hostnames and
verify TLS/proxy/ACME/rewrite behavior in isolated deployment tests. Never
assume `.htaccess` permissions or a local CGI simulation prove host security.
Use the development Tailwind style exception only where required, and tighten
production CSP for compiled CSS. Avoid relaxing the policy to fix a UI bug.

## Negative acceptance tests

Every authenticated feature must test unauthorized reads/writes, missing and
wrong CSRF tokens, wrong owner ID, invalid fields, stale version where applicable,
and confirm no mutation occurred on failure. For file features include size,
malformed content, traversal and executable-extension cases. Use synthetic
fixtures, no production data. Verify security headers on real responses.
Noindex/robots, UI hiding, HX-Request and AI tool permissions are not security
boundaries. See docs/SECURITY.md for the binding baseline.

## Perl-specific trust boundaries

Prefer fixed dispatch tables of trusted coderefs, never symbolic references,
string eval or dynamic module names from requests. `strict` and warnings are
engineering safeguards, not security sandboxes. Taint mode can be a useful
additional control where the CGI interpreter/host supports it, but does not
replace authorization, validation or safe APIs; test it explicitly before
changing deployment flags. Use list-form subprocess calls with an approved
absolute executable and controlled environment; validate arguments and protect
against option injection. Avoid subprocesses for simple Perl work.

Do not trust client MIME, filename, extension or path. Store uploads outside
public/ unless a reviewed publication pipeline explicitly allows safe static
formats, verifies content and blocks executable/active content. Bound expanded
archive size and file counts, disallow traversal and symlink escapes. Session
cookies and CSRF checks do not replace object-level authorization. Check the
response cache and log policy on both success and failure. Dependency releases
must be checked for target compatibility AND known vulnerabilities; 5.26.3
syntax compatibility is not proof of a supported or patched host runtime.

## Reading and authority

[PBP] I/O and error handling as background; [MASTER] secure programming topics as further reading; [perlsec](https://perldoc.perl.org/5.26.3/perlsec), [OWASP] for current web security guidance. See [REFERENCES](REFERENCES.md) for editions, scope and source links.

**Revision 3:** Feature-specific controls remain conditional, but the defensive CGI baseline is mandatory even for a read-only starter once adopted. See [CGI_SECURITY](CGI_SECURITY.md), [CGI_REQUEST_LIMITS](CGI_REQUEST_LIMITS.md), [CGI_ABUSE_PREVENTION](CGI_ABUSE_PREVENTION.md) and [CGI_HOST_HARDENING](CGI_HOST_HARDENING.md). Do not enable unsupported POST or uploads.
