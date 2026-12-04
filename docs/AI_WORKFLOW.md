# OpenCode and Codex workflow

## Project-local configuration

The root opencode.json targets **OpenCode V2**. Its matching project settings
override ordinary matching user-global settings; unmatched global settings,
merged instructions, agent overrides and higher-priority system/managed
settings can still apply. Global policies may outrank project policies.
Run from the repo root. Avoid adding another .opencode/opencode.json unless
you intend its higher local precedence. A resumed session may keep its model.
Check the installed version and model list, and resolve any conflicting
global instructions instead of silently overriding security policy.

AGENTS.md is naturally discovered by OpenCode and Codex. CONTEXT.md is loaded
explicitly by OpenCode. Codex and other agents are instructed to read it.
Keep these two concise because they are repeatedly injected. Detailed
architecture and domain rules live in other documents and are read on demand.
Before Perl changes load CODING_STANDARDS.md and docs/PERL_PERFORMANCE.md;
Level 1 performance, signatures, comments and namespace rules are binding.
Do not substitute a lightweight model's preferred style or drop tests.
PROGRESS.md is the short durable ledger, not a chat transcript.

## Free-model budget and selection

Default Flint 40B Free is a pragmatic starting model for routine coding,
not a guaranteed best Perl model. This configuration makes no claims about
the identities or capabilities of stealth models. Use only IDs actually
available in the OpenCode model picker and verify the price and current
privacy terms. Free capacity, model names and availability change.

| Model (OpenCode provider) | Suggested trial use |
| --- | --- |
| flint-40b-free | Default routine edits/tests/refactors |
| hy4-flash-free | Alternative for scoped edits; check current privacy policy |
| seaglass-alpha-free | Trial for straightforward implementation if permitted |
| tidepool-alpha-free | Trial for small, easily tested changes |
| iceman-free | Trial for local edits and test generation |
| big-pickle | Trial for simple repeatable tasks only if permitted |
| deepseek-v4.1-flash-free | Reserve for difficult debugging or complex design |
| mimo-v2.6-flash-free | Reserve for difficult implementation/reasoning |
| nemotron-3.5-lightning-free | Trial for routine code/documentation |
| nemotron-3.5-super-vl-free | Trial for work involving screenshots or visual context |

These are proposed workload roles, not verified Perl benchmark rankings.
Compare models against your own representative tests on a disposable branch:
compile, pass tests, adherence to package and naming rules, minimal diff,
security behavior, ability to finish, and quota consumed. Re-evaluate
if the catalog changes. If the default is unavailable, switch the current
session manually or change the project model. The title agent is also pinned
to Flint to avoid a paid/global maintenance model; change its model if Flint
becomes unavailable. Compaction inherits the active session by default.
Do not switch mid-change
without recording a checkpoint. No automatic multi-model fallback is
configured, and no OpenRouter is used. The provider policy allows OpenCode
only within the project but does not enforce a model's free price; selecting a
paid OpenCode model might incur charges. Use only currently designated free
models. Codex runs separately, not as a provider inside this config.

Free-model privacy varies by provider: do not assume it is confidential.
Check current retention/training policy for the specific model and your
organization. Keep customer/private data, keys and unapproved proprietary
source out of all prompts, context and tools. The read restrictions are
defense in depth, not a filesystem sandbox; shell/grep, MCP and global
instructions also need human review. Use a sanitized checkout or a separately
authorized provider for confidential work.

## Ordinary loop

1. State the smallest meaningful task with acceptance criteria. Example:
   "Add a read-only invoice list route; follow AGENTS and the existing
   response contract; include invalid-path coverage. No new dependencies."
2. Let build do the implementation and tests in the same session. Avoid
   repeatedly launching expensive subagents. Use plan for genuine complex
   architecture, not every small edit.
3. Read narrowly: targeted grep, related tests and relevant standards only.
   Work in complete slices: code + verification + short docs. Avoid dumping
   generated assets, whole repositories or huge logs into the context.
4. Config disables warming and speculative background compaction and limits
   retained tool output; automatic compaction stays enabled. This is a quota
   conservation preference, not a way to increase provider-side quota.
5. /verify runs the project checklist; /checkpoint updates PROGRESS.md. If
   the free tier stalls, resume from the ledger with another approved free
   model or a fresh task session. If the task is stable, keep the same
   session for maximum context continuity.
6. /handoff prepares an independent-review brief for Codex. Run Codex from
   the same checkout, preferably on a clean branch/worktree or focused diff.
   Give it the task and verify instructions, not unnecessary chat history.

## Codex independent review prompt

```text
Independently review the current implementation against AGENTS.md,
CONTEXT.md, relevant architecture/coding standards, and the stated task.
Read PROGRESS.md and the focused git diff. Check Perl 5.26.3-compatible signatures/preamble, mandatory function comments,
single-word namespace/path correspondence, exact .perltidyrc, Level 1/Level 2
performance and CGI dependency/XS policy, correctness, ownership/identity,
security, tests, architecture boundaries, and scope. Preserve protected
framework modules and inspect actual caller/route/template contracts.
Run perl script/verify.pl and other relevant available checks. List findings
by severity and concrete file/line. Do not trust prior claimed results.
Fix confirmed issues narrowly if authorized, add regression tests, rerun
checks, and report skipped checks and remaining risks. Do not push/deploy.
```

Avoid reviews automatically running another large model for trivial
formatting; batch logically related work for independent review. Do not
claim Codex reviewed a change unless review actually occurred.

## Model/config references

- https://opencode.ai/docs/config
- https://opencode.ai/docs/instructions
- https://opencode.ai/docs/compaction
- https://opencode.ai/docs/permissions
- https://opencode.ai/docs/policies
- https://opencode.ai/docs/formatters
- https://opencode.ai/docs/commands
- https://opencode.ai/docs/console/models

Validate the installed config against https://opencode.ai/config.json.
V1 uses different keys (permission/bash/task and command/agent singular);
this file is deliberately V2, not a mixed-version configuration.
