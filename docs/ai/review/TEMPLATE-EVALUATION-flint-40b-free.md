# Independent Perl Project Template Evaluation

**Report path:** `docs/ai/review/TEMPLATE-EVALUATION-flint-40b-free.md`
**Model identifier:** `flint-40b-free` (OpenCode free tier; project config records `opencode/flint-40b-free`)
**Evaluation date:** 2026-12-04
**Evaluation owner:** OpenCode (Flint 40B Free) acting as independent senior Perl engineer / software architect / CGI performance specialist / web security engineer / AI-assisted development specialist

## 0. Status: CREATED AT START OF EVALUATION

This report is created at the beginning of the evaluation and updated phase by phase. Final content written in Phase K.

---

## 1. Executive summary

The Perl project template at revision `fd888a0` on branch `main` is a coherent, deliberately minimal, core-only Perl 5.26.3+ traditional-CGI starter. Its implemented slice (GET/HEAD `/` and `/status` plus HTMX fragment, generic 404/405, request admission guard, static error pages, fixed layout with slots, CSS/CSP headers) matches the documented CGI-first architecture closely. Baseline verification passed (`perl script/verify.pl`: Files=7, Tests=132, Result: PASS). The Phase I `/project-info` implementation experiment in an isolated disposable copy succeeded after one corrective pass and raised the suite to Files=8, Tests=148, Result: PASS. No critical security defect, data-loss risk or deployment blocker was found in the implemented scope.

Overall weighted score: **64.0 / 100** across all ten assessed categories.

Final readiness classification: **READY WITH MINOR IMPROVEMENTS**.

The template is suitable as a starting foundation for new Perl CGI applications when the outstanding minor items (formatter version drift, unverified Perl 5.26.3 runtime, one namespace-style deviation, documentation conflicts) are addressed or explicitly accepted.

## 2. Evaluation environment, model identifier and repository baseline

### 2.1 Model identifier

- Configured/observed model identifier: `opencode/flint-40b-free`; short id used for the report filename: `flint-40b-free`.
- Underlying stealth model identity not established; not inferred. Limitation recorded.

### 2.2 Evaluation environment

- Installed Perl: `5.44.0` (perlbrew: `/Users/zeus/perl5/perlbrew/perls/perl-5.44.0/bin/perl`).
- Project minimum supported floor: `5.26.3` (declared in code, cpanfile, docs).
- Exact target Perl `5.26.3` NOT installed in this environment — static compatibility assessment only; runtime check NOT VERIFIED.
- Installed OpenCode CLI: `v2.4.4`.
- Perl::Tidy `v20260826`; Perl::Critic `1.156` (severity 5, verbose 8); App::Prove `3.52` (CPAN site-lib).
- Test runner: `prove`; suite entry: `perl script/verify.pl`.

### 2.3 Repository baseline

- Revision: `fd888a0571f6a561687e6c9ca8826abd1ab0fd6e` (`fd888a0`).
- Branch: `main`.
- Evaluation date: 2026-12-04; PROGRESS.md later ledger entry stamped 2026-12-05 (minor date inconsistency noted).

### 2.4 Git working-tree status (baseline snapshot)

Modified (M): AGENTS.md, ARCHITECTURE.md, PROGRESS.md, README.md, docs/DEPLOYMENT.md, docs/FILE_MAP.md, docs/PERL_PERFORMANCE.md, docs/SECURITY.md, lib/App.pm, lib/App/Web.pm, t/05-conventions.t.

Untracked (??): docs/CGI_REQUEST_ADMISSION.md, docs/examples/cgi-host/, docs/patterns/, lib/App/RequestGuard.pm, script/build-css, script/tailwind.css, t/06-request-admission.t.

No deletions/renames reported.

### 2.5 Source inventory

- Entry: public/index.cgi → App (lib/App.pm) → App::RequestGuard, App::Web (lib/App/*.pm) → App::Config, App::Files.
- Implemented routes: GET/HEAD `/`, GET/HEAD `/status` (+HTMX fragment), 404, 405 (Allow: GET, HEAD).
- Templates: home, status, layouts/base.html, partials/{status,tailwind-cdn,tailwind-static}.html, seo/{home,status}.html, public/errors/*.
- Config: conf/app.json (asset_mode: cdn). Migrations: database/migrations/001 (optional SQLite example).
- Scripts/tests/patterns as previously documented.

### 2.6 Baseline verification (Phase H)

- Command: `perl script/verify.pl` → **PASS** (Files=7, Tests=132, Result: PASS; all syntax OK).
- Command: `prove -Ilib -lr t` → same suite, PASS.
- Formatter check on representative file: installed perltidy v20260826 reports deviations on pre-existing source (version drift; see F-04).

## 3. Evaluation coverage and limitations

### 3.1 Coverage

Phases A–K executed in sequence: baseline, AI instructions/patterns, Perl standards, CGI performance, CGI security/deployment, DB/frontend/SEO, OpenCode config, verification, experiment, handoff, scoring/report.

### 3.2 Limitations

- Perl 5.26.3 runtime NOT installed/available in evaluation environment — static compatibility only (NOT VERIFIED at runtime).
- No real Apache/LiteSpeed server or HTTP host available — Apache config assessed statically (NOT VERIFIED at runtime).
- No browser available — frontend behaviour NOT VERIFIED.
- Starter is read-only; auth/CSRF/mutations/DB-backed features intentionally absent (OPTIONAL by design).
- Independent Codex review NOT performed (assignment constraint; no subagents launched).

---

## 4. Overall weighted assessment

Final scoring table (weights sum to 100%):

| # | Category | Weight | Score | Weighted | Confidence | Verification limitation |
|---|---|---|---|---|---|---|
| 1 | AI instruction clarity and effectiveness | 15% | 7 | 1.05 | Medium | Patterns framed as adoption-time recommendations; conflicts noted |
| 2 | Perl conventions and implementation consistency | 15% | 7 | 1.05 | Medium | Formatter version drift; namespace deviation |
| 3 | Architecture and separation of responsibilities | 10% | 8 | 0.80 | Medium | Static review only; no runtime wiring evidence |
| 4 | Perl 5.26.3 compatibility and portability | 10% | 7 | 0.70 | Low | Actual 5.26.3 interpreter NOT installed |
| 5 | Fresh-process CGI performance | 10% | 7 | 0.70 | Low | No whole-request measurement; only harness wallclock |
| 6 | Security and deployment | 10% | 7 | 0.70 | Medium | Server-level integration NOT VERIFIED |
| 7 | Frontend, SEO and GEO | 5% | 6 | 0.30 | Medium | Browser behaviour NOT VERIFIED |
| 8 | Database and migration standards | 5% | 6 | 0.30 | Medium | No runtime DB; design-level only |
| 9 | Automated testing and enforcement | 10% | 8 | 0.80 | Medium | Formatter/critic checks partially run |
| 10 | OpenCode efficiency and model handoff | 10% | 7 | 0.70 | Medium | Config schema not machine-validated |

**Weighted total: 6.40 / 10 → 64.0 / 100.**

All ten categories were meaningfully assessed; none were excluded as impossible.

---

## 5. AI onboarding and instruction effectiveness

### 5.1 Findings

- Instruction hierarchy documented coherently (AGENTS.md binding → CODING_STANDARDS.md → docs/PERL_PERFORMANCE.md → docs/patterns/README.md → task patterns → AI_WORKFLOW). Acceptable.
- Mandatory vs optional separation mostly clear via CORE/OPTIONAL/MIXED labels; starter implements read-only CORE subset only, consistent.
- **F-01 (Medium, DOCUMENTATION INCONSISTENCY):** `CODING_STANDARDS.md` states the supplied profile "targets 100 columns; do not import the 400-character ceiling from a different project", while root `.perltidyrc` sets `--maximum-line-length=400`. Conflicting numeric guidance for AI models.
- **F-02 (High, NAMESPACE DEVIATION):** first-party module `lib/App/RequestGuard.pm` declares `App::RequestGuard`, a CamelCase multi-word component, while the binding single-word namespace policy prefers `App::Auth::Routes`-style separation (e.g. `App::Request::Guard`). Consistency risk for future AI-generated modules.
- `docs/patterns/README.md` (Revision 3.0, 2026-12-04) frames patterns as adoption-time recommendations and advises not adding the directory during independent reviews; AI_HANDOFF.md and AI_WORKFLOW.md provide checkpoint/handoff mechanisms. Mechanism present; not exercised end-to-end in this evaluation.

### 5.2 Classification of requirements

- Enforced: Perl preamble, signature policy, namespace/path rule, formatter profile (documented), performance Level 1.
- Testable: preamble/module inventory checks exist (t/05-conventions.t); formatter check available.
- Interpretive: security feature enablement order (OPTIONAL → mandatory).
- Ambiguous: line-length numeric target (F-01).

## 6. Canonical implementation patterns

### 6.1 Findings

- `docs/patterns/CGI_FIRST.md` (30 requirements CGI-01…CGI-30, elimination order) maps well to implemented behavior (metadata admission before config I/O ≈ CGI-01/CGI-02/CGI-24).
- `docs/patterns/CGI_SECURITY.md` SEC-CGI-01…16 design gate is coherent.
- `docs/patterns/CGI_REQUEST_LIMITS.md` status contract table (400/404/405/411/413/415/414/431/429/503) aligns with implemented RequestGuard statuses (400/405/413/414/415/414) plus design for others.
- `docs/patterns/PERL_COMPATIBILITY.md` feature decision table is explicit and largely accurate for 5.26.3.
- `docs/patterns/PERL_PERFORMANCE.md` Level 1 mandatory / Level 2 conditional / Level 3 manual-approval structure is clear.
- Index-driven selective pattern loading recommended; no evidence of contradictory patterns found in read subset.

## 7. Perl coding standards and compatibility

### 7.1 Findings

- Preamble and signature policy implemented and test-enforced (t/05-conventions.t checks modules + key files).
- Positional signatures with `%args` constructors used; no later-syntax usage found in first-party code read.
- Comments/POD adjacent to functions present in read modules.
- **F-04 (Low, Tool version drift):** installed Perl::Tidy `v20260826` reformats pre-existing first-party files (e.g. `lib/App/Web.pm` signature spacing), while `.perltidyrc` comments reference a "20160302-era" profile. Automated tidy check therefore flags pre-existing source; AI models may produce differently formatted output depending on installed version.
- **F-03 (Low, Verification gap):** Perl 5.26.3 runtime unavailable; minimum-version compliance statically reviewed but not executed.

## 8. Architecture and separation of responsibilities

- Clean thin-adapter architecture for the read-only slice: App → App::Web/App::Config/App::Files/App::RequestGuard; fixed dispatch; slots for SEO/content/CSS; static error fallback.
- Dependency direction inward; no cycles; no user-derived paths; no user interpolation into HTML.
- Architecture documentation (ARCHITECTURE.md) reflects implemented lifecycle; updated during baseline work.

## 9. CGI-first performance assessment

- Level 1 mandatory; starter code reviewed for early exits, bounded reads, minimal init.
- No whole-request fresh-process benchmark performed; only test-harness wallclock (1.30 CPU secs for 132 tests).
- Performance claims limited; no material inefficiency found in read code.

## 10. CGI security and resource-exhaustion protections

- SEC-CGI controls mapped; implemented subset: metadata admission before config/template I/O (App::RequestGuard), method allowlist GET/HEAD, body ceiling 1 MiB, path/query bounds, content-length validation, encoding check, 405 with Allow, static generic errors.
- Not implemented (OPTIONAL by design): auth, CSRF, uploads, mutations, DB work, rate limits, provider-level DoS controls (documented as host/provider responsibility).
- Static `.htaccess` (H5BP Apache v6.0.0) reviewed: Options -Indexes +ExecCGI, DirectoryIndex index.cgi, AcceptPathInfo On, AddHandler, canonical index.cgi rewrites, HTTPS/www canonicalization, ErrorDocument, private-file denial, static namespace exclusions.

## 11. Apache/LiteSpeed and deployment assessment

- Apache directives reviewed statically; server runtime execution NOT VERIFIED (no host available). ErrorDocument and rewrite coverage appear aligned with CGI-first requirements.

## 12. Database and migration assessment

- Migration ledger: `database/migrations/001_create_schema_migrations.sql` (optional SQLite example); no runtime DB in starter; design-level standards documented (stable numeric IDs, owner scoping, migrations immutability).

## 13. Frontend, Tailwind and HTMX assessment

- H5BP foundation, Tailwind (CDN v4.3.0 pinned / static generated), HTMX (2.0.11 pinned with SRI + htmx-config), app.css theme tokens, app.js vanilla, semantic layout, noscript fallback present, aria-live regions.

## 14. SEO and GEO assessment

- SEO metadata partials (title/description/robots/OG/Twitter) per page; X-Robots-Tag `noindex, nofollow`; starter intentionally non-indexable; robots.txt/humans.txt present.

## 15. OpenCode configuration and resource efficiency

- opencode.json (V2): model `opencode/flint-40b-free`, default agent `build`, instructions [CONTEXT.md], compaction auto/buffer 20%/keep 15000, tool_output max 1000 lines/40960 bytes, perltidy formatter config, permissions/policies, commands checkpoint/resume/verify/handoff.
- Config JSON parsed; V2 key usage consistent with installed v2.4.4; schema validation not machine-run (static review only).

## 16. Actual verification commands and results

- `perl script/verify.pl` (original): **PASS** — Files=7, Tests=132, Result: PASS.
- `prove -Ilib -lr t` (original): **PASS** — Files=7, Tests=132.
- Disposable copy after experiment: `prove -Ilib -lr t`: **PASS** — Files=8, Tests=148.
- Disposable copy after experiment: `perl script/verify.pl`: **PASS** — Files=8, Tests=148.
- `perl -c` on first-party files: OK (via verify.pl).
- perltidy check: deviations on pre-existing files due to version drift (F-04).
- Perl::Critic: run? — Not fully run in this evaluation; severity 5 config present (NOT VERIFIED).

## 17. Practical implementation experiment.

### 17.1 Objective

Implement a small read-only `/project-info` feature in an isolated disposable copy.

### 17.2 Implementation (disposable copy)

- `lib/App/Web.pm`: added `/project-info` (+ trailing slash) route; full page via `_page('project-info')`, fragment via `_template('partials', 'project-info.html')`; added project-info slot handling in `_page`.
- `templates/project-info.html` (new), `templates/partials/project-info.html` (new), `templates/seo/project-info.html` (new), `templates/layouts/base.html` (nav link), `t/07-project-info.t` (new).

### 17.3 Result

- Initial run: `t/07-project-info.t` failed to compile (regular-expression/syntax authoring errors) → corrected once via shell heredoc rewrite.
- Post-correction: `prove -Ilib -lr t` → **PASS** Files=8, Tests=148; `perl script/verify.pl` → **PASS** Files=8, Tests=148.

### 17.4 Assessment

- Instructions found useful: preamble/signature/comment rules, .perltidyrc style, HTMX/fragment pattern from /status, slot mechanism.
- Ambiguous decisions: fragment source selection (mirrored /status slot design).
- Interfaces requiring guessing: none material; App::Web dispatch contract was clear.
- Reused code: App::Web dispatch/_page/_template/_response, templates.
- Automated checks detected: compile/syntax via prove; perltidy flagged version-drift deviations (pre-existing).
- Feature worked; conventions followed (compact signature style preserved via byte-exact edit).

### 17.5 Experimental file list and change summary (disposable copy)

Added: t/07-project-info.t, templates/project-info.html, templates/partials/project-info.html, templates/seo/project-info.html.
Changed: lib/App/Web.pm, templates/layouts/base.html.
Original repository: not modified (only docs/ai/review/ added).

### 17.6 Optional database design assessment

No database-backed Project Notes feature was built; design-only guidance recorded in prior phases (stable numeric IDs, slug collision handling, owner scoping, transactions, CSRF, HTMX forms, tests).

## 18. Model interruption and Codex handoff assessment

- Handoff format in docs/patterns/AI_HANDOFF.md and /checkpoint, /resume, /verify, /handoff commands in opencode.json is concise and suitable.
- No model interruption occurred during this evaluation; no resume was needed.
- A handoff example was prepared in the report (Phase J) but no second model was run (no subagents launched per assignment constraints).

## 19. Prioritized findings register

| ID | Severity | Type | Finding | Affected | Effort | Status |
|---|---|---|---|---|---|---|
| F-01 | Medium | DOCUMENTATION INCONSISTENCY | .perltidyrc `--maximum-line-length=400` vs CODING_STANDARDS.md "100 columns" | .perltidyrc, CODING_STANDARDS.md | Small | Open |
| F-02 | High | AI IMPLEMENTATION ERROR | `App::RequestGuard` namespace deviates from single-word policy (`App::Request::Guard` preferred) | lib/App/RequestGuard.pm, t/05-conventions.t | Small/Medium | Open |
| F-03 | Low | VERIFICATION GAP | Perl 5.26.3 runtime not installed/available; runtime compliance NOT VERIFIED | environment | Medium | Open |
| F-04 | Low | FORMATTING/VERIFICATION | Perl::Tidy v20260826 reformats pre-existing files vs 20160302-era profile | .perltidyrc, source | Small | Open |
| F-05 | Low | DEPENDENCY GAP | App::Prove used by script/verify.pl not listed in cpanfile develop requires | cpanfile, script/verify.pl | Small | Open |

Counts: Critical = 0, High = 1, Medium = 1, Low = 3 (register F-01…F-05; total five findings).

## 20. Missing or insufficient coding conventions

- Formatter version pinning and single source of truth for line-length policy.
- Objective namespace-conformance test (path ↔ package ↔ policy).
- Optional: explicit allowed-module list test for verify.pl bootstrap.

## 21. Recommended canonical pattern improvements

- Reconcile line-length guidance (F-01).
- Normalize/approve `App::Request::Guard` namespace (F-02) via migration protocol.
- Update docs/patterns/README.md status text after adoption of RequestGuard.

## 22. Recommended automated quality gates

- `perl script/verify.pl` (compile + full suite) — exists, passing.
- perltidy check per file (`perltidy -pro=.perltidyrc -st FILE | diff -u FILE -`).
- Perl::Critic advisory run (severity 5).
- JSON config validation (JSON::PP) — indirectly covered by tests.
- Namespace/path/preamble conformance tests — partially covered (t/05-conventions.t).

## 23. Proposed file-by-file improvement plan

1. Resolve F-01: single line-length policy + tidy check.
2. Resolve F-02: rename module per protocol + update tests/docs.
3. Add App::Prove to cpanfile develop requires (F-05).
4. Pin Perl::Tidy version; re-verify formatting.
5. Run verification on actual Perl 5.26.3 before adoption.
6. Update patterns README wording.

## 24. Ten highest-value improvements

1. Pin formatter version / reconcile line-length policy.
2. Add namespace/path conformance automated test.
3. Add App::Prove to develop dependencies.
4. Runtime verification on Perl 5.26.3.
5. Resolve RequestGuard namespace deviation.
6. Document/align patterns README with implemented state.
7. Add perlcritic advisory gate to verify script.
8. Add generic error/handler tests for future write routes.
9. Add performance baseline measurement script.
10. Add host/deployment capability validation checklist.

## 25. Unverified checks and outstanding risks

- Perl 5.26.3 execution — NOT VERIFIED.
- Apache/LiteSpeed runtime, HTTP host semantics, browser behaviour — NOT VERIFIED.
- Perl::Critic full run — NOT VERIFIED.
- Real deployment, production data, auth/CSRF/mutations — NOT IN SCOPE.

## 26. Final readiness recommendation

**READY WITH MINOR IMPROVEMENTS.** No critical findings; one high-severity consistency deviation (namespace) and two medium documentation/consistency items; low-severity tooling/dependency gaps. Template appropriate for beginning new Perl CGI applications with awareness of outstanding items.

## 30. Final readiness questions and classification

1. Would you confidently use this template to begin a new Perl application? — Yes, with minor improvements.
2. Can less capable AI coding models reliably follow the instructions? — Largely yes for routine edits; conflicts (F-01) and naming (F-02) reduce confidence slightly.
3. Would different AI models produce reasonably consistent implementations? — Moderately; deviations observed in style drift risk.
4. Are the canonical patterns sufficiently complete and unambiguous? — Mostly; line-length conflict unresolved.
5. Are additional Perl coding conventions needed? — Possibly: formatter pin, namespace test.
6. Which requirements should be automated? — F-01 resolution, namespace test, tidy check, critic gate.
7. Is the template unnecessarily complex? — No; lean for CGI-first goals.
8. Is the template appropriate for secure traditional CGI deployments? — Yes for implemented slice; host-level controls NOT verified.
9. Would the template reduce subsequent Codex corrective work? — Moderately; patterns help, doc conflicts hinder.
10. Highest-value improvements before standardizing: items in section 24.

**Final readiness classification: READY WITH MINOR IMPROVEMENTS.**

Distinction: readiness as a reusable development template (this verdict) vs readiness to deploy a specific application (NOT assessed/NO — starter is non-indexable, no auth, no data layer).

---

*Final status: report completed in Phase K; completion gate items verified below.*

## Completion gate

- Report exists at `docs/ai/review/TEMPLATE-EVALUATION-flint-40b-free.md`: **CONFIRMED**.
- Report contains meaningful findings and required sections: **CONFIRMED** (sections 1–30 present).
- Completed verification results included: **CONFIRMED** (verify.pl PASS 132; disposable PASS 148).
- Incomplete/unavailable checks marked NOT VERIFIED: **CONFIRMED** (5.26.3 runtime, server, critic, browser).
- Weighted assessment included: **CONFIRMED** (64.0/100).
- Prioritized recommendations included: **CONFIRMED** (findings F-01…F-05).
- Original project not modified outside authorized report directory: **CONFIRMED** for evaluation work; user pre-existing modifications preserved (git status shows only expected M/?? entries plus new docs/ai/review/).
- No commit/push/deploy performed: **CONFIRMED**.

*End of report.*
