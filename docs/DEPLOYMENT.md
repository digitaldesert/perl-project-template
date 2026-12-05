# Deployment on CGI-capable hosting

Before staging, verify the active 1 MiB document-root directive and provider protections in [CGI request admission](CGI_REQUEST_ADMISSION.md).

## Assumptions

Apache 2.4.57+ compatible CGI (BNE rewrite flag), domain root, HTTPS configured by the host, and
the entire repo located outside the public directory except public/ itself.
Use Apache config when available; .htaccess is for limited shared hosting.
LiteSpeed hosting should be verified for equivalent directives and PATH_INFO.
No persistent worker, reverse proxy, Node process or SSH access required
on the server. A local nginx-only server, including many PHP development
stacks, does not execute CGI without an appropriate CGI gateway.

## Host setup

1. In the host control panel set DocumentRoot to
   `/home/your-account/your-project/public` (adapt the account/path).
   The other directories remain outside DocumentRoot. If a host cannot
   map the domain to public/, obtain a safe hosting layout before deploying;
   never serve the repository root. Do not move private files into public_html
   to make relative paths work.
2. Verify Apache modules mod_cgi or mod_cgid, mod_mime, mod_dir, mod_rewrite,
   mod_authz_core; optional mod_headers and mod_deflate. Verify
   .htaccess overrides for Options (including ExecCGI, Indexes, MultiViews),
   FileInfo, Indexes and AuthConfig. Some providers refuse directives or
   assign CGI handlers themselves. Ask the hosting administrator rather than
   removing security protection blindly. If using a vhost, this is a typical
   directory policy (adapt actual absolute path):

   ```apache
   <Directory "/home/your-account/your-project/public">
       AllowOverride Options FileInfo Indexes AuthConfig
       Require all granted
   </Directory>
   ```

   Do not globally grant access to the project parent. The shipped .htaccess preserves the supplied H5BP Apache Server Configs
   v6.0.0 file and adds a small CGI-specific block. [Review the supplied H5BP
   directives](https://github.com/h5bp/server-configs-apache) and possible
   host restrictions, including mod_setenvif, mod_expires, mod_filter, security
   headers and symlink options. GET/HEAD requests for /index.cgi and
   /index.cgi/<route> redirect to the equivalent pretty URL; non-GET/HEAD
   requests do not receive this CGI canonicalization redirect. / and all
   non-file, non-directory application routes map internally to index.cgi
   with PATH_INFO, preserving query strings and methods. The app returns
   404 for unknown routes. Static assets, error pages, well-known resources
   and standalone CGI scripts bypass application routing. Only trusted
   .pl, .plx and .cgi files are CGI executables; do not permit script uploads
   in public/. Verify this in staging, not merely via CGI environment tests.
3. Verify actual interpreter version and executable path. The checked-in CGI
   uses portable `#!/usr/bin/env perl`. Many hosts require an absolute CGI
   interpreter; if your HostArmada account specifically supplies
   `/usr/bin/perlml`, confirm its version and set that shebang on the deployed
   copy. Do not assume it exists on every host or on macOS. Preserve Unix LF
   endings. Configure Perl module paths according to host instructions.
   In a derived Mojito project preserve the actual configured entrypoint
   filename and shebang, environment and private config; do not assume the
   generic App adapter is a Mojito application.
4. Test locally with the target interpreter, optionally build static CSS
   using the standalone CLI and set asset_mode=static. Upload required
   project folders and public files preserving layout. Do not upload .git,
   coding-agent instructions, tests, developer caches, logs, local secrets
   or DB fixtures to public/. Never upload a full working checkout into
   the public root. The CGI only needs lib/, conf/app.json, templates/
   and public/ for this starter.
5. Use least privileges, owner-only write where possible; CGI and scripts
   executable (often 755), read-only content generally 644, private secrets
   and storage according to host identity/permissions (not world writable).
   Do not use chmod 777. Ensure SFTP transfer preserves correct permissions.
6. On staging, HTTPS and access control (host authentication or restricted
   IP) precede any sensitive data. robots.txt is not access control.
   Verify headers and real browser behavior before launch.

## HTTP smoke test

Use the real HTTPS site URL of your staging domain:

```sh
BASE=https://example.org  # replace with YOUR staging domain
curl -i "$BASE/"
curl -i "$BASE/status"
curl -I "$BASE/index.cgi"
curl -I "$BASE/index.cgi/status?example=1"
curl -i -H 'HX-Request: true' "$BASE/status"
curl -I "$BASE/status"
curl -i -X POST "$BASE/status"
curl -i "$BASE/nonexistent"
curl -i "$BASE/assets/css/app.css"
curl -i "$BASE/robots.txt"
curl -i "$BASE/conf/app.json"
curl -i "$BASE/.git/config"
```

Expected: full HTML, full HTML, 301 to /, 301 to /status?example=1,
fragment HTML, headers only, 405 + Allow, 404, CSS, robots text, and last
two paths 403/404. Never test against a
random third-party service; example.org is illustrative only.
Check actual HTTP status even when custom ErrorDocument is used. Validate
root DirectoryIndex, /status internal rewrite and the canonical redirect
from `/index.cgi/status`. Query strings must survive, and pretty POSTs must
reach the app without method-changing CGI canonicalization redirects when
using the canonical HTTPS hostname. Verify 403/404 for missing/static
script paths as appropriate, and CGI execution for any intentionally
public .pl/.plx/.cgi script. If PATH_INFO is not passed correctly or a
rewrite flag is unsupported, fix host routing before publishing.
The static public/assets and public/errors pages must not launch Perl.
Make sure unsupported file types never serve source.
Check CDN, CSP, error handling, keyboard navigation and JavaScript-disabled
fallback. Verify without a development-only cache, and on a real host.

## Error and caching policies

The server points 400/403/405 to 4xx, 404 to its own page; 500 to its own page,
502/503/504 to 5xx. Static pages remain available when Perl startup fails.
CGI supplies its own response status, cache policy and CSP. mod_headers
adds security headers for static content. Test module availability:
if mod_headers is absent, ask the host for equivalent static headers.
The supplied H5BP mod_expires section defaults to a long lifetime for many
static assets. Review this explicitly: use versioned/fingerprinted asset
URLs or configure short caching for non-fingerprinted app.css/app.js. Never
cache user-specific HTML/fragments publicly. The supplied HTTPS and non-www
redirect rules are active and depend on HTTP_HOST, TLS and hosting topology;
verify the host rejects unrecognized Host values, reverse-proxy TLS behavior,
canonical hostname and ACME exceptions before launch. For a local HTTP-only
site, use an approved local vhost/override rather than blindly deploying the
production redirect rules. HSTS requires a separate reviewed domain decision.

## Rollback

Keep the previous release outside DocumentRoot, record configuration,
back up any data, and plan reversible file swaps or host release rollback.
Test database changes on a disposable copy first; restore rehearsed backups
if a migration is irreversible. Do not roll back or migrate live data
without owner authorization. If serving 500, check host error logs for
CGI handler, interpreter, permissions, dependency and script syntax issues.
Do not leak internal exceptions in HTML.
