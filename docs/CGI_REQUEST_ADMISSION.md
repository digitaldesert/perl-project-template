# CGI request admission

The packaged baseline is the saved `template.v3.zip`, not a live Git
checkout. The CSS build helper and input are present; neither is required
to start the read-only sample. The original CGI handler and rewrite rules,
including the distinction between GET/HEAD redirects and internal
routing of other methods, are unchanged.

## Enforced defaults

| Boundary | Budget or behavior |
| --- | --- |
| Apache document root | `public/`; `LimitRequestBody 1048576` if the host permits it |
| CGI path | 2,048 bytes |
| CGI query string | 4,096 bytes |
| CGI declared body | At most 1,048,576 bytes before dispatch, even for unsupported methods |
| Reference routes | GET/HEAD with zero body bytes and absent/identity content encoding |
| Unsupported methods | 405 with `Allow: GET, HEAD` when admission metadata is valid and under the absolute ceiling |
| Invalid or excessive metadata | Fixed 400, 413, 414 or 415, as applicable; HEAD stays bodyless |

There is no POST endpoint, form parser, upload, decompression, authentication
or state change in this starter. The guard never reads STDIN and rejects
before configuration or template I/O. The 1 MiB ceiling is **not** a
permission for a derived application to accept a 1 MiB form. When adding
an authorized write route, set a smaller explicit per-route budget,
require a valid length and allowed media type, enforce parser complexity
limits, read exactly once and run CSRF and authorization checks before
mutation. See the [bounded reader example](patterns/examples/cgi-security/README.md).

## Provider checks before deployment

- Confirm the exact Perl interpreter and modules used by CGI, the web
  server’s CGI framing behavior, and Apache 2.4.57+ rewrite flag support
  (or equivalent provider behavior). On HTTPS staging, check direct
  GET/HEAD redirects with query strings, pretty routes and generic
  responses, HTMX fragments, and static assets. Non-GET methods at the
  CGI adapter are not canonicalized to GET; test actual host HTTP-to-HTTPS
  behavior separately before enabling any future write route.
- Confirm the host applies the core body limit before, or at the input
  boundary of, CGI. If the host rejects the directive in .htaccess, move
  the limit to the permitted vhost/provider layer with the host’s help.
  The Perl metadata check remains in place but cannot replace HTTP
  framing, protect static resources, or prevent a CGI process being spawned.
  See [Apache LimitRequestBody](https://httpd.apache.org/docs/2.4/mod/core.html#limitrequestbody).
- Confirm provider request-read deadlines, header limits, account/process
  concurrency, and appropriate edge rate limits. These are host controls,
  not implemented by the application. Keep server-only example directives
  out of .htaccess. See the [provider example](examples/cgi-host/apache-provider.example.conf).
- Verify 413 behavior and a normal request again after host configuration.
  Do not use production load or high-volume tests.

## Local verification

Run `perl script/verify.pl` and, separately,
`(cd docs/patterns/examples/cgi-security && prove -l t/guard.t)`.
The main suite exercises the real CGI executable in fresh processes,
including boundary, rejection, HEAD, and HTMX behavior. That is not a
live Apache/LiteSpeed, browser, or exact-interpreter compatibility test.
