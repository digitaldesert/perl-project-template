# Parallel CGI requests and contention

MIXED. Different requests are separate processes and can overlap. Perl globals do not coordinate them. Establish invariants and durable atomic operations before concurrency tuning.

- No check-then-insert without durable uniqueness; use constraints, atomic updates or correct transactions. Version-check updates and scope by owner. Idempotency for retried expensive mutations uses a bounded, durable, owner-scoped key and stored outcome; no repeat side effect.
- SQLite WAL can permit overlapping readers/writer; still one writer. Verify local filesystem suitability and host SQLite support, bounded busy timeout, short write transactions and recovery. Do not hold locks during network I/O or render. Rollback or discard unusable handles after failures; see DATABASE_STORES.
- File locks coordinate only cooperating processes. Use fixed private lock locations, finite waits or nonblocking lock, safe atomic publication; never remove a live lock file to break contention. No global request lock.
- Admission at proxy/provider is preferred; app rate limiter must be durable, atomic, bounded and inexpensive. Avoid per-hit unbounded files, session creation, log writes or DB transactions. No reliance on spoofable forwarding headers. See CGI_ABUSE_PREVENTION.
- Account concurrency/CPU/memory quotas and overload response policy must be measured; fail cheap with 503 and reasonable Retry-After where appropriate, not endless retries. 429 for applicable caller quotas. No request-triggered background forks.

Verify two-process races, retries, slow operations, lock release after failure and state integrity with synthetic data. Run load tests only on approved isolated environment with capped concurrency. [SQLite WAL](https://www.sqlite.org/wal.html), [SQLite busy_timeout](https://www.sqlite.org/pragma.html#pragma_busy_timeout).
