# Request-local and cross-request caching

MIXED. Request-local memoization is not persistent CGI caching. State/package/singleton variables and DB handles die with process. OS page cache may survive; do not confuse a fresh process with a cold OS cache.

| Mechanism | Use and constraint |
| --- | --- |
| Local variables | Reuse config/service/lookup inside one request only. |
| Public static assets | Versioned URLs, long immutable caching only if bytes never change at URL. |
| Public dynamic HTML | Explicit freshness and invalidation; conditional responses when worthwhile. |
| Authenticated/sensitive | Default no-store; no shared cache or cross-user fragments. |
| Disk/template cache | Only with approval, evidence, size quota, permissions, invalidation and safe concurrent generation. |

Include all representation dimensions (locale, full page vs HX-Request, etc.) in cache policy; use Vary where needed, avoid unbounded variant keys. A validator must describe the actual representation; never let a 304 bypass auth. Do not cache responses with session tokens, CSRF or private data in shared caches. Avoid attacker-controlled cache keys/paths; bound key length/cardinality. For approved disk caching: private directory, fixed hashed key derived from validated dimensions, atomic same-directory publication, restrictive modes, bounded lock waits, quota/eviction and cleanup outside request; stale fallback only for public data under defined policy. No cache stampede (single generator, bounded wait or safe stale public response). Test miss/hit, concurrent writers, failure, stale invalidation and user isolation. [RFC 9111](https://www.rfc-editor.org/rfc/rfc9111), [Apache caching](https://httpd.apache.org/docs/2.4/caching.html).
