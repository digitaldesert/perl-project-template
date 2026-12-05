# Resource budgets and ceilings

CORE. Every new route has a bounded contract. The following are proposed starter defaults, not measurements or a universal specification. Tighten by route; raise only with explicit rationale, capacity test and server/CGI agreement. Disabled feature means no request allowance. MiB = 1,048,576 bytes. Validate decoded as well as encoded sizes.

| Resource | Candidate baseline |
| --- | --- |
| GET/HEAD body | 0 bytes; reject nonzero body under starter policy. |
| Unsupported mutations | 405; no body parse. |
| Enabled login | 8 KiB body, 8 fields; password max agreed with auth policy, no silent truncation. |
| Enabled ordinary form | 64 KiB body, 64 fields, bounded per field. |
| Enabled JSON API | 256 KiB body, depth 16, 1,000 nodes, per-string and array limits. |
| Enabled uploads | Disabled by default; optional 8 MiB/file, 1 file, 10 MiB total multipart body incl. overhead, quota. |
| Deployment hard body ceiling | 1 MiB absent upload routes; 10 MiB only if needed and approved. |
| Query string / path | 4 KiB / 2 KiB, raw bytes; normalize once, preserve route contract. |
| Parameter count / name | 64 / 128 bytes, reject ambiguous scalar repeats. |
| Pagination | Default 25, maximum 100 rows, bounded offset or keyset. |
| CSV import (optional) | 1,000 rows, 64 columns, bounded cell/record size; byte limit still applies. |
| DB wait | Initial candidate 1 s busy timeout; no unbounded retries. |
| Outbound HTTP | Initial candidate 2 s connect, 5 s total, explicit response cap; fit route deadline. |
| Dynamic execution | Initial target 5 s ordinary, 15 s approved heavy; host hard timeout separately configured. |
| Logging | Bounded record (e.g. 2 KiB), rotation and quota; sampled rejection diagnostics. |

Timeouts must be enforceable by actual APIs; CGI wall-clock limits and host process termination are distinct from idle I/O timers. Do not assume alarm can interrupt XS/DB calls or guarantee cleanup. Use bounded library timeouts and provider hard resource limits; no new dependencies without approval. Bound upload/image/archive expansion, search result/regex work, exports, external redirects and response bytes; calculate input-amplification risk. Rate and concurrency limits require baseline load measurements; see CGI_ABUSE_PREVENTION. Do not claim measured gains without data. See CGI_REQUEST_LIMITS, CGI_BENCHMARKING.
