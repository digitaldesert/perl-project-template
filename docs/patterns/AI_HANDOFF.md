# AI execution, checkpoint and independent review

CORE. Follow AGENTS.md and docs/AI_WORKFLOW.md. This pattern supports changing
OpenCode models without wasting context or asking Codex to redo the work.

## Before editing

Read applicable instructions, git status and the focused diff. Identify the
actual architecture and nearest working example. Record scope, acceptance
criteria, selected patterns, dependencies and any needed exceptions. Reuse
existing layers. Do not read every pattern or launch subagents by default.

## Checkpoint format for PROGRESS.md

Use the existing file and commands `/checkpoint`, `/resume`, `/verify` and
`/handoff` if supported by the installed project configuration. Keep one short
current ledger, not a running transcript. Illustrative entry (not actual work):

```markdown
## Active task: add read-only About page

- Baseline: <actual commit or worktree baseline>
- Model: <observed model ID, or unknown>
- Acceptance: GET and HEAD /about, normal metadata, 405 for POST.
- Patterns: CONTROLLERS, TEMPLATES_AND_SEO, TESTING.
- Decisions: fixed trusted templates; no renderer or new dependencies.
- Completed: <actual completed steps and paths>
- Remaining: <concrete remaining work>
- Tests: <actual commands, versions, results; not-run if applicable>
- Known risks: <specific unresolved issues and limitations>
- Next step: <one actionable step>
```

Record actual state at a meaningful milestone, before a model switch, or when
blocked. If a quota interrupts work before checkpoint, the incoming model must
inspect git status/diff and reconstruct only verified progress. Do not claim
an unfinished test passed or overwrite unrelated user changes. Do not put
secrets, private logs, model reasoning or entire conversation transcripts here.

## Handoff for Codex

Give the reviewer the original task, baseline, focused diff, acceptance tests,
changed files, chosen patterns, decisions, actual test results and limitations.
Ask for independent review of behavior, security, minimum Perl compatibility,
comments, signatures, naming, exact formatter, CGI performance, architecture
and regression risk. Correct verified defects, preserve unrelated work and do
not expand scope into a redesign. Ask the reviewer to distinguish confirmed
findings, risks and optional improvements, and report what was actually run.

## Improving patterns after reviews

Collect independent model findings on the same baseline. Test disputed
recommendations. Prefer a single approved example and an objective test over
several conflicting prose rules. Adopt revised patterns through normal Git
review. Do not auto-apply an AI's suggestions or alter standards simply to
make a model pass. Compare implementation diffs and actual test outcomes;
model self-assessment alone is not evidence of consistent code.

## Evidence contract for model changes

Tag a recommendation as target-documented, literature-informed, project rule,
measured, or unverified. Do not call a micro-optimization a best practice just
because a model suggests it. For changes to signatures, context, reference
ownership, Unicode, SQL or module loading, identify the behavioral difference
and add a regression. Preserve the approved root formatter and namespace rules.
Discover first-party Perl files by extension and recognized Perl shebang,
including extensionless scripts in any directory; exclude vendor/generated
files explicitly, not by assuming a fixed source tree. Review nonstandard
executables before compiling them because BEGIN blocks run during compilation.

Use the source links in REFERENCES only as needed. Prefer the exact 5.26.3
Perldoc over newer examples and record any deviation. Report separately
syntax checks, executed behavior, real CGI/HTTP checks and measured performance.
A different model must reproduce evidence rather than accept prior assertions.
Do not mandate reading every book or pattern on every task.

## Reading and authority

[PBP] consistent conventions, testing and debugging; [MASTER] evidence-driven diagnosis. This handoff workflow is a local project design, not a claim from those publications. See [REFERENCES](REFERENCES.md) for editions, scope and source links.

For CGI changes record pre-implementation decisions from [CGI_FIRST](CGI_FIRST.md), the resource budget and abuse controls from [CGI_SECURITY](CGI_SECURITY.md), actual tests, measurements and host capability gaps; distinguish proposed defaults from measured limits.
