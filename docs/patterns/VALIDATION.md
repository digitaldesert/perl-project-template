# Pattern package validation — revision 2.0

Executed 2026-12-04 in an isolated temporary directory using extracted code
blocks. The source was the supplied pattern archive, not template.v3.zip.
The earlier archive's VALIDATION.md reported 104 v3 assertions, seven example
module compilation checks and 27 example/extra assertions. Those are historical
claims in the supplied file, not results reproduced in this revision.

## Executed checks

| Check | Result |
| --- | --- |
| Standalone Perl modules (`perl -I<temp-lib> -c <module>`) | 9 passed |
| POD (`podchecker <module>`) | 9 passed |
| Extracted TESTING.md standalone suite (`prove -I<temp-lib> -v <temp-test>`) | 55 assertions passed, 1 file |
| JavaScript blocks (`node --check <temp-file>`) | 2 passed |
| SQL migration 002 with synthetic version-001 ledger | Passed, Python sqlite3 |
| Scoped uniqueness, cross-owner write denial, version conflict, rollback, integrity, repeat rejection and deliberate mid-migration failure | Passed, Python sqlite3 |
| Local Markdown link targets, code fences and ZIP integrity | Passed |

Runtime: Perl v5.40.1 (x86_64-linux-gnu-thread-multi), SQLite 3.46.1 via Python,
Node v22.16.0 for development-only syntax checks. No runtime dependency was
installed. No production data, web application or host was contacted for testing.
The nine modules include a store which compiles without DBI because it accepts
an injected handle. This is not DBI execution. The SQL test used a synthetic
predecessor with the columns required by the example (version, name), not the
actual v3 migration 001. No performance improvement was measured or claimed.

## Reproduce locally

1. Extract only the fenced `perl standalone` blocks into an isolated tree.
   Map each package to `lib/<package components>.pm`; the standalone TESTING.md
   block goes in `t/patterns.t`. Never install these example modules into an
   application solely for verification.
2. With the target interpreter selected, compile each module using its lib
   path, run podchecker if available, and run the extracted suite using
   `prove -Ilib -v t/patterns.t` under the same interpreter. Confirm the harness
   is actually running the target Perl. Check the exact root formatter profile.
3. Run the SQL block against a disposable database using the actual migration
   001 and chosen runner; verify rollback and constraints. Test DBI and its
   driver with separate connections and fault scenarios, especially failed
   commit and failed rollback. Verify the driver quarantine contract.
4. Run the actual project's full test suite and isolated Apache/LiteSpeed CGI
   and browser checks before adopting application code. For performance changes
   follow CGI_PERFORMANCE with baseline/candidate measurements.

## Not verified / adoption gates

- Exact target Perl 5.26.3 execution and shared-host builds, dependencies,
  security patch status and ABI. Syntax was reviewed against the 5.26.3
  documentation but the available interpreter is newer.
- Original template v3 code, root AGENTS.md, CONTEXT.md, CODING_STANDARDS.md,
  docs/PERL_PERFORMANCE.md, .perltidyrc or its full test suite: not in the ZIP.
- Exact Perl::Tidy/Perl::Critic checks: tools unavailable in this environment.
  All example formatting remains subject to the actual project profile.
- Real DBI/DBD::SQLite tests, actual migration ledger/runner, SQLite contention
  and physical transaction state on failure: DBI not installed here.
- Actual Text::Xslate rendering, real parser, auth/CSRF/session implementation,
  HTTP server rewrites, TLS, host restrictions, real browser swaps/CSP/CDN,
  generated CSS and AI model adherence. These require the actual application.
- Fresh-process CGI latency, memory and XS tradeoffs: no application or target
  workload available. Complexity estimates are analytical, not timings.
- Full-text audit of commercial Perl books: public descriptions, chapter
  previews and technical references were used; see REFERENCES.md.

The pattern library is documentation ready for project review, not a
certification of application, shared-host, security or performance readiness.

## Revision 3.0 validation (2026-12-04)

The preceding section is historical v2 evidence, not rerun here. Revision 3 used the exact v2 pattern ZIP. The actual application template.v3.zip, Perl 5.26.3 interpreter and shared-host environment were unavailable. Standalone Example::CGI::Guard compiled on Perl 5.40.1; prove -l t/guard.t passed 44 assertions (valid/malformed/overflow length, method, query/path budgets, media/encoding, exact reads, truncation, binary bytes). No dependencies installed. The example does not implement a complete request parser or rate limiter. The Apache configuration is advisory and not activated or verified on the target host. No app integration, real HTTP protection, exact target compatibility or performance improvement is claimed. All new limits are proposed baseline values pending real workload and hosting verification.
