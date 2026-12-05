# Independent Perl Project Template Evaluation

**Report status:** IN PROGRESS — updated incrementally; see section history at end.

- **Model identifier:** `big-pickle` (provider `opencode`). Identity is self-reported by the
  runtime model metadata; no independent verification of the underlying model was performed.
- **Evaluation date:** 2026-12-05 (UTC).
- **Repository revision:** `fd888a0` (short SHA), branch `main`.
- **Working-tree status:** dirty (pre-existing user changes present, unrelated to this
  evaluation). See baseline below.
- **Perl:** 5.44.0 (darwin-2level) installed on the evaluation host. Project floor is 5.26.3.
- **OpenCode:** v2.4.4.
- **Tools:** perltidy, perlcritic, prove, cpanm, sqlite3, jq all present.

---

## 2. Evaluation environment, model identifier and repository baseline

### Environment

| Item | Value |
|---|---|
| Date (UTC) | 2026-12-05 |
| Model | big-pickle (opencode) — self-reported |
| OpenCode | v2.4.4 |
| Perl | 5.44.0 (darwin-2level) |
| perltidy / perlcritic / prove | present (perlbrew 5.44.0) |
| sqlite3 | /usr/bin/sqlite3 |
| jq | /usr/bin/jq |

### Repository baseline

```
$ git rev-parse --short HEAD   -> fd888a0
$ git branch --show-current    -> main
$ git status --porcelain
 M AGENTS.md
 M ARCHITECTURE.md
 M PROGRESS.md
 M README.md
 M docs/DEPLOYMENT.md
 M docs/FILE_MAP.md
 M docs/PERL_PERFORMANCE.md
 M docs/SECURITY.md
 M lib/App.pm
 M lib/App/Web.pm
 t/05-conventions.t
?? docs/CGI_REQUEST_ADMISSION.md
?? docs/ai/
?? docs/examples/cgi-host/
?? docs/patterns/
?? lib/App/RequestGuard.pm
?? script/build-css
?? script/tailwind.css
?? t/06-request-admission.t
```

The working tree contains substantial pre-existing user work: a new `docs/patterns/`
library, request-admission guard, Tailwind build script and tests. This evaluation treats
the **current working tree** as the baseline (not committed `fd888a0`), because the task
says to review the project as it currently exists. These changes are preserved untouched
except for this report.

### Source layout

- `lib/App.pm` (lifecycle adapter), `lib/App/{Config,Files,Web,RequestGuard}.pm`
- `public/index.cgi` (CGI entrypoint), `public/.htaccess`, `public/assets/{css,js}`,
  `public/{robots,humans}.txt`, `public/errors/*`
- `templates/` (home, status, layouts/base, partials, seo/)
- `conf/app.json`; `database/migrations/`; `database/data/`
- `script/verify.pl`; `t/00..06-*.t`
- Engineering docs: AGENTS.md, CONTEXT.md, ARCHITECTURE.md, CODING_STANDARDS.md,
  DESIGN_SYSTEM.md, PROGRESS.md, QA_CHECKLIST.md, README.md, docs/*.md, docs/patterns/*

### Initial observations

- The project is a generic read-only CGI starter (GET/HEAD `/` and `/status`), with an
  in-progress request-admission (body limits / early rejection) addition.
- An existing evaluation report for another model (`flint-40b-free`) is present under
  `docs/ai/review/`; per instructions it was **not read** and is preserved.
- The test/config/tooling stack is present locally, so most baseline checks are runnable.

> Sections are populated incrementally. See "Report update log" at the end for progress.
