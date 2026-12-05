# Fresh-process benchmark and regression protocol

CORE. Baseline and candidate must be behaviorally/security equivalent and use the same exact Perl executable, dependencies, request environment, data and host. Test representative cheap, ordinary, heavy and rejected requests. A local CGI harness bypasses HTTP; real isolated Apache/LiteSpeed validation is also required. Do not send load to production or public sites.

1. Compile/test baseline and candidate; retain CGI status, headers, body and state assertions. Verify rejection before expensive service initialization.
2. Record OS, interpreter, modules, configuration, workload, data sizes and limits; no secrets in report.
3. Alternate baseline/candidate independent processes; collect >=20 samples per case, preferably >=100 for meaningful p95; distinguish first-run vs warmed OS caches. Use monotonic high-resolution external timing if supported.
4. Measure median/p95 wall time, CPU, RSS (platform units), output bytes, SQL count/rows, connection count, optional diagnostic module/file counts. Distinguish RSS sum from actual physical memory (shared pages). Measure diagnostics separately from baseline timing.
5. Test controlled concurrent requests and rejected/malformed inputs with low initial concurrency and hard stop conditions. No production tests or provider-limit stress without approval.
6. Report raw samples, variability, correctness, rejected alternatives, limits and host parity. Set project-specific regression thresholds after baseline; investigate noisy changes rather than invent an improvement.

Illustrative direct invocation for existing status route: `REQUEST_METHOD=GET PATH_INFO=/status HTTP_HX_REQUEST=true /usr/bin/time -p perl public/index.cgi > /dev/null`. Check actual route and interpreter first; this is not an HTTP benchmark. For POST, set exact byte CONTENT_LENGTH and CONTENT_TYPE and provide binary stdin. Time only after establishing equivalent responses and side effects. Do not use a warm microbenchmark to justify XS or eager module loading. See CGI_PERFORMANCE and [perlperf](https://perldoc.perl.org/5.26.3/perlperf).
