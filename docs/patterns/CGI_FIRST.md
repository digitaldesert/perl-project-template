# CGI-first engineering — pre-implementation gate

CORE; proposed binding policy when adopted in AGENTS.md. Target Perl 5.26.3, conventional native CGI, shared hosting, no persistent worker assumption. Correctness, security, portability and readability are constraints, not negotiable optimizations. Consult CGI_SECURITY for the equally mandatory defensive gate.

## Decision order

1. Eliminate requests: static public resources, browser caching and client-only behavior (never move authorization to the client).
2. Eliminate unnecessary initialization: cheap bootstrap, fixed route table, required security checks, deferred route-specific services.
3. Eliminate I/O: only needed DB connections, queries, file operations and remote calls.
4. Eliminate computation: appropriate algorithms, early exits, bounded work, reuse invariants.
5. Eliminate allocations: bounded buffers, avoid copies where ownership allows, paginate.
6. Eliminate output: appropriate HTML, fragment, JSON, static error or download; no unnecessary duplicate render.
7. Measure whole fresh requests; verify same security and behavior.

## Thirty engineering requirements

| ID | Requirement |
| --- | --- |
| CGI-01 | Minimal bootstrap; no full application initialization for a cheap rejection. |
| CGI-02 | Resolve route before expensive route-specific work; retain required universal security checks. |
| CGI-03 | Lazy construction of expensive services when needed. |
| CGI-04 | Reuse request-local objects, config and handles. |
| CGI-05 | No dependency on process memory surviving a request. |
| CGI-06 | Separate migrations, provisioning, maintenance and batch jobs from ordinary CGI. |
| CGI-07 | Consider direct and transitive dependency costs. |
| CGI-08 | Evaluate deferred require for optional expensive modules; preserve compile-time semantics. |
| CGI-09 | Use explicit imports; no gratuitous exports. |
| CGI-10 | Constructors avoid unrelated I/O and side effects. |
| CGI-11 | Compare XS and pure Perl with total request cost, not category. |
| CGI-12 | Avoid repeated filesystem discovery; trusted fixed registries or reviewed manifests. |
| CGI-13 | Connect to DB only when needed. |
| CGI-14 | Reuse per DB and role; no fictitious cross-request connection pools. |
| CGI-15 | Bounded query counts, rows, columns and search complexity. |
| CGI-16 | Short write transactions; independent validation before locks. |
| CGI-17 | Bound contention, retries and concurrency. |
| CGI-18 | Minimize filesystem scans, repeated reads and path resolution. |
| CGI-19 | Static-first delivery for explicitly public safe assets. |
| CGI-20 | No session creation or write without need. |
| CGI-21 | Explicit cache eligibility and isolation. |
| CGI-22 | Render only required representation. |
| CGI-23 | Avoid duplicate frontend requests and needless polling. |
| CGI-24 | Validate method, route, length and media before parsing. |
| CGI-25 | Bound working memory, result sets and uploads. |
| CGI-26 | Bound external operation time and bytes. |
| CGI-27 | Avoid unnecessary subprocesses; no shell from input. |
| CGI-28 | Benchmark independent CGI processes and actual HTTP deployment. |
| CGI-29 | Verify host permissions, capabilities and supported runtime. |
| CGI-30 | No speculative complexity or unsupported improvement claims. |

## Required assessment (before edits)

For every task, consider the following; report only relevant decisions, not a full essay for trivial changes. For a new subsystem, put the matrix in the implementation plan. Inspect the existing route, dependency graph and tests first.

| Question | Decision/evidence to record |
| --- | --- |
| Can CGI be bypassed safely? | Static asset/cache/client behavior; security boundary. |
| What must load? | Mandatory bootstrap, optional services, imports, initialization costs. |
| How is the request bounded? | Method/media, byte/field/depth limits, timeout, rejection status. |
| Where is identity enforced? | Auth/CSRF/ownership and cache scope. |
| What is the work per input? | Time and space complexity; maximum input and output. |
| What I/O is needed? | DB connections, queries, locks, file/network calls. |
| What persists? | Request-local vs durable state, invalidation and quota. |
| What can run concurrently? | Race conditions, contention, admission and failure recovery. |
| Which alternatives were considered? | Reuse first; Level 1, conditional Level 2; reject Level 3 without permission. |
| How is it verified? | Regression tests, exact target interpreter, fresh-process/HTTP benchmarks and host checks. |

Use existing project performance policy in docs/PERL_PERFORMANCE.md. Level 1 is routine; Level 2 needs justification and evidence; Level 3 is human-only unless explicitly approved. No new dependency, infrastructure or architecture by implication. See CGI_BOOTSTRAP, PERL_DEPENDENCIES, CGI_CACHING, CGI_CONCURRENCY, CGI_RESOURCE_BUDGETS, CGI_BENCHMARKING and CGI_SECURITY. Authority: [perlperf](https://perldoc.perl.org/5.26.3/perlperf), [CGI RFC](https://www.rfc-editor.org/rfc/rfc3875), [REFERENCES](REFERENCES.md).
