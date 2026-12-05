# Defensive CGI engineering — mandatory baseline

CORE even for read-only starter; feature-specific security remains OPTIONAL until enabled, then mandatory. The goal is to reject unauthorized, malformed or disproportionate work at the earliest safe layer. No security control is optional merely because it costs CPU. No application can guarantee DDoS resistance on shared hosting.

## Required design gate

| ID | Requirement |
| --- | --- |
| SEC-CGI-01 | Explicit route/method/media allowlists; unsupported operations do not reach parser/business code. |
| SEC-CGI-02 | Web-server hard request body limit plus stricter per-route CGI byte limits before reading STDIN. |
| SEC-CGI-03 | Validate decimal CONTENT_LENGTH without integer overflow; bounded exact-byte read, reject truncation, no EOF drain. |
| SEC-CGI-04 | Bound URI/query, fields, duplicate scalar values, nesting, strings, array entries and decoded data. |
| SEC-CGI-05 | No uploads or request decompression unless explicitly enabled; validate both actual and expanded sizes. |
| SEC-CGI-06 | Provider/client admission before expensive operations; durable bounded app quotas where needed. |
| SEC-CGI-07 | Slow-client protection and hard process/concurrency limits at web-server/provider layer. |
| SEC-CGI-08 | Bounded DB work, transactions, contention, retries and external I/O. |
| SEC-CGI-09 | Auth, object-level authorization, CSRF and safe sessions on all applicable routes. |
| SEC-CGI-10 | Fixed trusted dispatch, no user-selected require, template, executable, path or arbitrary URL. |
| SEC-CGI-11 | Escaped output, bound SQL, safe cookies and headers; no raw exception output. |
| SEC-CGI-12 | Public document root only; deny executable/active uploads, private secrets and internal files. |
| SEC-CGI-13 | Bounded logs, caches, temporary files, mail, jobs and persistent rate-limit state. |
| SEC-CGI-14 | Static error pages independent of CGI and generic errors; preserve protocol/security semantics. |
| SEC-CGI-15 | Exact host/runtime/library patch and capability checks; no unsupported deployment claims. |
| SEC-CGI-16 | Verify malformed, oversized and unauthorized requests have no side effects and do not initialize unnecessary services. |

## Before implementation

Identify abuse case, amplification ratio (CPU, queries, disk, response, external charges), explicit budget, enforcement layer, failure response, recovery and tests. Examples: login password hashing needs admission before hashing without disclosing account existence; search has bounded terms, pagination and query complexity; imports are separately authorized and quota-limited. Never weaken password hashing or use a homegrown security primitive for speed. Avoid exposing diagnostics and never trust forwarded identity except from configured trusted proxies. Untrusted input includes CGI env vars, cookies, database data, upstream responses and uploaded data. Do not log credentials, CSRF/session tokens, raw bodies or secrets.

## Release gates

Reject or flag any enabled feature lacking a budget, verified authorization or recovery. Verify actual CGI handler, public root, HTTPS, rewrite behavior, static error pages, request limits and host-level controls. Test locally with synthetic fixtures; no load against live hosting without authorization. Document provider gaps; for significant exposure without upstream admission protection seek provider/CDN mitigation before release. See CGI_REQUEST_LIMITS, CGI_ABUSE_PREVENTION, CGI_HOST_HARDENING, SECURITY and CGI_RESOURCE_BUDGETS. Authority: [OWASP DoS](https://cheatsheetseries.owasp.org/cheatsheets/Denial_of_Service_Cheat_Sheet.html), [OWASP Input Validation](https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html), [Apache security tips](https://httpd.apache.org/docs/2.4/misc/security_tips.html), [perlsec](https://perldoc.perl.org/5.26.3/perlsec).
