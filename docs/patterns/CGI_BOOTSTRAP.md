# Minimal CGI bootstrap and route-first dispatch

CORE. Preserve the actual starter lifecycle documented in CONTROLLERS. Do not invent framework APIs or reimplement existing functionality.

## Sequence

1. Web server serves authorized public static assets and rejects protocol/connection abuse.
2. Entry point sets trusted paths, runtime and minimum response/error handling. Validate bounded CGI metadata; route through a fixed registry. Do not derive package names, paths or method names from input.
3. Match method and route; return inexpensive static/generic error with correct status and Allow where relevant. Validate length and content-type policy before body parsing or expensive libraries.
4. Apply applicable admission and authentication, CSRF and authorization. If tokens live in form bodies, bounded parsing must precede token verification; no business side effects until verified. Preserve concealment policy on private routes.
5. Initialize only needed domain/store/renderer; consume input once, perform work within limits, emit once. HEAD and 204/304 body rules apply.

Prefer separate liveness and DB readiness contracts; liveness must not scan directories, open DB or disclose internal diagnostics. Do not move protected content to public static files. No automatic migration, installation or plugin scan at startup. A missing essential dependency should fail safely; validate availability at deployment.

Illustrative service accessor (assumes approved class, signature preamble, request-local hash):

```perl
sub report_service ($context) {
    return $context->{report_service}
        if defined $context->{report_service};
    require App::Reports;
    return $context->{report_service} = App::Reports->new();
}
```

Do not blindly move use to require: import, prototypes, pragmas and registration may need compile-time behavior. Never use dynamic require from request data. Test cheap GET, HEAD, missing route, wrong method, rejected length, normal protected route and missing dependency; assert unused expensive modules/DB/services are not initialized on paths where unnecessary. See CGI_REQUEST_LIMITS, CGI_FIRST and CONTROLLERS.
