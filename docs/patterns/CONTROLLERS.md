# Controllers, routing and response contracts

MIXED. The v3 starter has no installed routing framework, form parser or auth
middleware. Its real lifecycle is `public/index.cgi` -> `App->run` ->
`App::Web->dispatch` -> `App::Web->emit`. Inspect those files before changes.

## Existing read-only vertical slice

The actual App::Web dispatcher supports explicit request hashes (method, path,
hx_request), fixed GET/HEAD paths, trusted layout slots, and a response hash
with status, alternating header name/value array and body bytes. Use that
contract until an approved architectural change. Do not invent `render`,
`redirect`, `param`, `session` or `register` methods for this starter.

Illustrative insertion inside existing `App::Web::dispatch`, **after** the
GET/HEAD guard and **before** the 404 fallback:

```perl
if ($path eq '/about') {
    return $self->_response('200 OK', $self->_page('about'));
}
```

This requires trusted `templates/about.html` and `templates/seo/about.html`.
Follow the existing home/status pattern. Update tests for GET, HEAD, wrong
method, unknown route and metadata. `_page` is a private existing helper;
call only from the owning module. Do not use request paths as template names.
`_response` owns common headers, `emit` owns output. Do not print from an action.

## Optional dynamic application

After selecting a real parser/renderer/framework, document its actual APIs in
CONTEXT.md and ARCHITECTURE.md. Reuse existing routes and action conventions.
A controller's order of operations is:

```text
resolve route + method -> bounded parse -> auth/ownership + CSRF (as applicable)
-> field validation -> call domain service/store -> choose response -> emit once
```

Never implement a mutation before the security foundation exists. Resolve
identity from a trusted session, not submitted owner_id; handle malformed input
without leaking raw exceptions. Make authorization specific to the operation
and resource. Do not trust HX-Request as authorization.

| Situation | Response policy |
| --- | --- |
| GET / HEAD | 200 or appropriate error; HEAD never emits body |
| Unsupported method | 405 with accurate Allow |
| Malformed request | 400; 413 for oversized body; 415 unsupported media |
| Invalid fields | 422 (or established project policy) with safe field errors |
| Unauthenticated | Project auth policy, e.g. login redirect for page |
| Forbidden | 403 or consistent concealed-resource 404 policy |
| Missing resource | 404 |
| Stale write / identity conflict | 409 with recovery guidance |
| Successful ordinary form | 303 to safe local GET destination |
| Successful HTMX mutation | 200 fragment or deliberate HX-Redirect policy |
| Unexpected failure | Generic 500, private sanitized diagnostics |

Use HTTP status and headers as transport, not domain return codes. No raw input
in Location, cookies, headers, file paths or command arguments. Preserve common
security/cache headers across pages/fragments/errors. Do not bypass request
handling merely because the response is an HTMX fragment.

## HTTP parsing and dispatch precision

Do not let a route or request parameter become a Perl package, method, file or
shell command name. Bound method, URI, header and body sizes at the server and
parser. For CGI, read the body according to a validated CONTENT_LENGTH and the
approved parser; handle short reads, unsupported encodings and malformed
percent escapes. Do not assume STDIN ends at the declared body size or read
until EOF without a bound. Avoid re-parsing the same body in each layer.
Distinguish absent and empty fields; reject ambiguous repeated scalar values.

HEAD follows GET status/header semantics but emits no body; if Content-Length
is sent it must describe the corresponding GET representation. Do not emit a
body for 204 or 304. `405` includes the actual allowed methods. A response
emitter owns CGI header syntax and byte encoding and refuses control characters
in header values. Avoid status/Location conventions that trigger unintended CGI
server redirects. Choose bounded output and one emission point. Test headers
and body separately, including exceptions before headers.

Perform authentication before expensive business work; authorization must
still use the exact validated resource identity. Preserve the original route
contract and use a single implementation for normal and HTMX requests.

**Verify:** actual route dispatch and caller contracts, not fabricated APIs;
GET/HEAD/POST behavior, URL rewriting on real server, error status, query/body
preservation, authorization, CSRF, no output before response emission.

## Reading and authority

[PBP] subroutines, modules, error handling; [MP] Functions. [CGI], [HTTP], [OWASP] provide web-specific requirements; legacy Perl CGI recipes are not current security guidance. See [REFERENCES](REFERENCES.md) for editions, scope and source links.

Apply [CGI_BOOTSTRAP](CGI_BOOTSTRAP.md) and [CGI_REQUEST_LIMITS](CGI_REQUEST_LIMITS.md) before route-specific initialization. Enforce body ceilings before the parser and preserve existing GET/HEAD contracts; do not enable mutations implicitly.
