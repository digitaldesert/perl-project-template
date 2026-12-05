# Dependency loading and CGI cost

CORE. Preserve approved dependency policy and exact target interpreter. Use existing vetted functionality before adding a module. Security-sensitive primitives are never replaced with homemade variants to reduce startup.

| Candidate | Evaluate |
| --- | --- |
| Core module | Verify it is present on target and check actual imports/XS. |
| Pure Perl | Compilation, transitive imports, memory, execution cost, maintenance. |
| XS | ABI, compiler/install needs, native libraries, loading and execution cost. |
| Deferred require | Route frequency, compile-time semantics, missing module failures. |
| New framework | Not authorized by this pattern; show need and alternatives. |

Use explicit imports or `use Module ();` when no imports are required. Inspect %INC after representative paths in a separate diagnostic run; module count is an indicator, not a cost measurement. Inspect CPAN metadata and full dependency tree using approved local tools, do not install without authorization. Record Perl version, module versions, host architecture, known vulnerabilities and availability. Old supported syntax does not imply an unpatched Perl 5.26.3 runtime is safe: obtain host patch/support status or raise release blocker. Measure full process before replacing implementation. A rarely invoked feature can defer approved expensive dependencies; keep mandatory security and error handling available. No dynamic require, runtime network install or untrusted @INC. See CGI_BENCHMARKING, PERL_COMPATIBILITY, [perlmod](https://perldoc.perl.org/5.26.3/perlmod), [perlfunc require](https://perldoc.perl.org/5.26.3/functions/require).
