# Abuse prevention and resource exhaustion

CORE. No per-process rate limiter is effective across fresh CGI invocations. Prefer upstream admission to prevent spawning CGI processes. Request body limits alone do not protect login hashing, expensive search, mail or DB work.

| Threat | Defensive control |
| --- | --- |
| Flood / connection exhaustion | Provider/CDN/WAF rate & concurrency controls, origin access restricted to trusted upstream where feasible. |
| Slow clients | Server request-read deadlines and minimum data rate; provider CGI execution limits. |
| Repeated login/reset | Per-account plus per-source and global budgets; generic responses; progressive delay/challenge upstream, no sleep holding CGI processes. |
| Search/report/export | Bounded query terms, regex/input lengths, indexes, max rows/bytes, operation quota; separately authorized batch workflow. |
| Form retries / duplicate mutations | Durable scoped idempotency, uniqueness, short transactions. |
| Disk exhaustion | Body/expanded-size limits, private upload quotas, bounded temp/cache/log state, rotation and cleanup. |
| External calls / email | Destination allowlist, DNS/redirect/address checks as applicable, bounded time/bytes, outbound quota and safe failure. |
| Regex/JSON/CSV amplification | Bounded input, nesting, field counts, linear or reviewed regex; no attacker-provided regex. |

Candidate initial limits to tune after normal-traffic measurement: login 5 failed attempts/account/15 min plus source/global budget; reset/email 3 per account/hour plus global budget; expensive export 2/min/authenticated account; no upload until enabled. Do not treat these as automatic bans or universal defaults. Avoid account enumeration and denial of service via hard victim lockouts; combine identity/source/global limits, progressive challenges and safe recovery. Shared IPs/NAT and IPv6 address ranges need consideration. Do not trust X-Forwarded-For from arbitrary clients; configure trusted proxy and verify REMOTE_ADDR semantics at the host. WAF does not substitute for app authorization.

If provider rate limiting unavailable, propose an approved durable atomic bounded limiter using existing storage; no per-request directory scan, unbounded key cardinality, per-IP files, synchronous external calls or automatic new service. Limit state TTL/cardinality and key length, cleanup outside request, define behavior when store is unavailable (fail closed for expensive mutations; deliberate safe policy for public content), avoid turning every anonymous request into a DB write. Never automatically block based solely on User-Agent. Use 429 for caller-specific policy; 503 for transient capacity. No sleep-based throttling within CGI. Log only sanitized bounded metadata; use aggregate metrics at upstream where available. Review false positives, privacy, and quota bypass. Test atomic decisions with separate processes, limits and recovery on isolated environment. [OWASP DoS](https://cheatsheetseries.owasp.org/cheatsheets/Denial_of_Service_Cheat_Sheet.html), [OWASP Authentication](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html).
