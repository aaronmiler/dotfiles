---
name: pr-brief
description: Map a branch's changes into a paste-ready PR comment that orients reviewers, plus a private self-review checklist for the author. Runs cold from git alone. Use when asked for a PR brief, before requesting review, or before starting a review.
---

# PR Brief

Produce two things from a branch's changes:

1. **Author checklist (private).** Things to fix or answer before asking for review. Printed in the terminal only and never part of the comment.
2. **Reviewer brief (paste-ready).** A PR comment that orients reviewers: what changed, where to spend attention, what's safe to skim, and how to verify. The author reads it, edits it, and posts it under their own name.

This is a map, not a review. Do not judge correctness, approve, score, or leave style nits. Describe what changed, point at where attention is warranted and why, and phrase concerns as questions for a human. The humans make every call.

## Modes

- `/pr-brief`: author checklist + reviewer brief (default, for the PR author)
- `/pr-brief reviewer`: reviewer brief only, for someone reviewing a branch they didn't write

## Requirements

**Required:** a git repository with the branch checked out. Nothing else.

**Used if present, never assumed:**
- `gh` CLI (for PR title/body and base branch). Check with `command -v gh` and whether it is authenticated. If it is missing or fails, carry on without it.
- `RISK.md` or `CODEOWNERS` at the repo root (or `.github/`, `docs/`), which shows which paths the team treats as sensitive. If neither exists, rely on the diff alone.
- Chat or session context from the session that wrote the code. Use it if it's there; never require it.

Run end to end without stopping to ask questions. Put gaps in the output.

## 1. Find the base

Try in order and use the first that works:
1. `$PR_BASE` env var
2. `gh pr view --json baseRefName -q .baseRefName` (only if gh is available)
3. `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`)
4. Whichever of `main` or `master` exists locally or on origin

If a remote exists, fetch the base quietly; if fetching fails, use the local ref. Diff against `git merge-base <base> HEAD`. If no base can be found, say so and stop.

## 2. Gather

- `git diff --stat <merge-base>...HEAD`
- `git diff <merge-base>...HEAD`
- `git log --format='%h %s%n%b' <merge-base>..HEAD`
- Intent, from whatever exists: the PR title/body (gh), commit messages, the branch name, changed comments/docs, and the names of added or changed tests. Treat ticket IDs as labels only.
- Context beyond the diff where needed: read full changed files and `git grep` for callers of changed functions.
- Sensitive areas: any paths listed in RISK.md/CODEOWNERS, plus anything in the diff that involves DB migrations/schema, auth or permissions, money movement or fee/pricing calculation, tenant isolation, external APIs/webhooks, config/env/feature flags, dependencies, or deleted/skipped tests.

## 3. Author checklist (terminal only)

Print under a plain heading `Author checklist (not for the PR)`. List only real items, at most ~6:
- Changed behavior with no test change: name it
- Things that look unintended: debug output, commented-out code, unrelated files, leftover TODOs
- Questions a reviewer will likely ask that the PR description doesn't answer yet
- Placeholders in the reviewer brief that only the author can fill in

If nothing comes up, print "Nothing flagged."

## 4. Reviewer brief (paste-ready PR comment)

Write it as GitHub-flavored markdown that renders cleanly when pasted into a PR comment:
- Write in the author's voice, addressed to reviewers ("The main change is…", "Worth a careful look:"), with no "AI" framing in the body.
- Use relative file paths in backticks. No local absolute paths, no terminal output.
- Do not use `- [ ]` task-list checkboxes.
- Put long or optional detail in `<details><summary>…</summary>` blocks so the comment stays short.
- Mark anything only the author can supply as `<!-- TODO(author): … -->` so it shows up while editing but stays hidden if forgotten.
- Leave out any section with nothing worth saying. A small CRUD change should be a few lines.

Template:

```markdown
### Review guide

**What this does:** <1–3 sentences on what changed and why.>

**Touches:** <sensitive areas found in the diff, comma-separated, or "nothing sensitive". Factual, no grade.>

**Worth a careful look**
- `path/to/file` — <what changed and why it deserves attention>
- ...
(2–5 items, most important first.)

**Safe to skim:** <renames, generated code, glue, moves>

<details><summary>Blast radius</summary>

- Data: <schema/migration effects, backfills, irreversible writes, or "none">
- Callers/consumers: <what else depends on the changed code>
- Config/flags/deps: <changes, or "none">

</details>

<details><summary>How to verify</summary>

- Tests: <what existing/new tests cover; note changed behavior without tests>
- Manual: <concrete steps with expected results>
- Rollback: <revert / flag off / migration down; note anything that can't be undone>

</details>

**Open questions:** <things the author wants input on, or assumptions a reviewer should check. Omit if none.>

<sub>Drafted with pr-brief; reviewed and edited by the author.</sub>
```

In `reviewer` mode, use the same structure but write it as notes for the reader rather than a comment from the author, and leave out the footer.

## 5. Rules

- Don't walk through the diff file by file. Point at what matters and say why.
- Be specific: name files, functions, and behaviors. No generic advice.
- Keep observations separate from inferences. Say "unsure" when you are.
- Concerns are questions ("Is X intended when Y?"), not findings ("Bug: X").
- Plain, neutral language.

## 6. Deliver

- Print the author checklist first (default mode), then the reviewer brief inside one fenced ```markdown block so it copies cleanly.
- Also write the reviewer brief alone to `.pr-brief.md` at the repo root, so it can be piped (`pbcopy < .pr-brief.md`, `gh pr comment -F .pr-brief.md`). Tell the author it's there. Suggest adding `.pr-brief.md` to `.git/info/exclude` if it isn't ignored.
- Never post, push, or edit the PR yourself unless explicitly asked.
