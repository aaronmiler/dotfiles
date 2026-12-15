---
name: pr-brief
description: Draft a reviewer-orientation brief (risk tier, where to look, blast radius, QA plan) for the current branch's PR, working cold from the repo like a CI step. Use when asked for a PR brief.
---

# PR Brief

Produce a short brief that orients a reviewer who did NOT write this code: how risky it is, where to look first, what it touches, and how to verify it.

**Assume a cold start.** Everything must come from the repository, git history, and the PR itself, exactly as it would in a CI job. Chat or session context is optional extra input, never a requirement. Run end to end without asking questions; put gaps in the brief instead.

The brief supports human review; it does not replace it. Do not approve, and do not call the change safe. Never post, push, or open a PR unless explicitly asked.

## 1. Gather inputs

1. **Base branch.** In order: `$PR_BASE` if set; `gh pr view --json baseRefName` if a PR exists; otherwise `main` (fall back to `master`). Run `git fetch origin <base>` if the base ref isn't available locally. Diff against `git merge-base origin/<base> HEAD`.
2. **Diff and history.**
   - `git diff --stat <merge-base>...HEAD`
   - `git diff <merge-base>...HEAD`
   - `git log --format='%h %s%n%b' <merge-base>..HEAD`
3. **Intent sources (cold).** Use whatever exists, in this order:
   - The PR title/body: `gh pr view --json title,body` (skip if `gh` is unavailable or there is no PR)
   - Commit messages and bodies
   - Branch name and any ticket ID in it or in commits (e.g. `ENG-123`). Treat a ticket as a title only; do not assume it has a description
   - New or changed code comments, docstrings, READMEs, ADRs in the diff
   - Test names added or changed (they often state intended behavior)
4. **Session context (optional).** If this is running inside a session that produced the change, also use the agreed plan, constraints, and anything left out of scope. Never depend on it.
5. **Critical paths.** Read `RISK.md` at the repo root if it exists and match every changed file against its globs. If it is missing, use the default rules in step 2 and note that the team should add one.
6. **Mechanical signals.** Scan the diff for: DB migrations or schema changes, auth/permission code, money movement or pricing/fee calculation, tenant-isolation logic, external API or webhook integrations, config/env/feature-flag changes, dependency changes, deleted or skipped tests, new public endpoints.

To understand impact, read beyond the diff when needed: open the full changed files and search for callers of changed functions (`git grep`).

## 2. Assign the risk tier

Rules first, judgment second.

- **High:** any changed file matches a `high` path in RISK.md, OR the diff contains a migration/schema change, auth/permission logic, money movement or fee calculation, or tenant-isolation logic.
- **Medium:** matches a `medium` path, OR touches shared libraries/utilities, external integrations, config/flags, or dependencies.
- **Low:** everything else (typical CRUD, UI, copy, internal tooling).

The PR's tier is the highest tier any single change reaches. You may RAISE the tier with a stated reason. Never lower it below what the rules give.

## 3. Write the brief

Use exactly these sections, in this order. Keep Low-tier briefs under ~200 words; High-tier briefs can run longer but stay skimmable.

```markdown
## PR Brief

**Risk: <High | Medium | Low>** — <one line: which rule or reason set the tier>

### Intent
<1–3 sentences: what the change appears to do and why. End with "(Inferred from: <PR body | commits | branch | code/tests>)". If intent can't be determined with confidence, say so and add it to Open questions.>

### Read these first
- `path/to/file.ext` — <why this is the part that matters>
- ...
(2–5 items, ordered by risk.)

### Safe to skim
<Mechanical changes, renames, generated code, glue. One line.>

### Blast radius
- Data: <schema/migration changes, backfills, irreversible writes — or "none">
- Callers/consumers: <what else depends on changed code>
- Config/flags/deps: <changes, or "none">

### Verification
- Covered by tests: <what the existing/new tests actually exercise>
- **Not covered:** <changed behavior with no test coverage — required; write "nothing identified" only if you checked>
- Manual QA: <concrete steps with expected results>
- Rollback: <revert, flag off, migration down — and anything that can't be undone>

### Open questions
<Anything the reviewer or author should resolve: unclear intent, assumptions you made, suspicious changes, edge cases with no handling. Omit only if genuinely none.>
```

## 4. Writing rules

- Do not narrate the diff file by file. Point to what matters and why.
- Be specific: name files, functions, and behaviors. No generic advice ("ensure proper error handling").
- "Not covered" is the most important field. Look for changed code paths with no corresponding test change and say so plainly.
- Separate what you know from what you inferred. When unsure, say "unsure".
- Plain, neutral language. No filler.

## 5. Deliver

- Always write the brief to `.pr-brief.md` at the repo root and print it.
- If running interactively, offer (do not do automatically) to use it as the PR body via `gh pr create` / `gh pr edit`.
- In CI or any non-interactive run, stop after writing the file; the workflow decides whether to post it.

## RISK.md format (for reference)

If the repo has no RISK.md, include this starter in the brief's closing note:

```markdown
# Critical paths

## high
- src/payments/**        # money movement, settlement
- src/billing/fees/**    # fee/pricing calculation
- src/auth/**            # authn/authz
- src/tenancy/**         # tenant isolation
- db/migrations/**

## medium
- src/integrations/**    # PMS/POS/partner APIs, webhooks
- src/lib/**             # shared utilities
- config/**
```
