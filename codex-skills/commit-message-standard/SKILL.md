---
name: commit-message-standard
description: Use whenever creating, amending, reviewing, or recommending git commits, commit messages, PR descriptions, or changelog entries. Applies Justin's preferred durable commit style across projects: issue-key-aware subjects, clear scope, meaningful bodies, verification, and future-agent handoff context.
---

# Commit Message Standard

Use this skill before committing changes or drafting commit messages for Justin's projects.

## Observed Preference

The preferred style comes from the stronger Baseline Global, Destiny Songs, Tablinum Luris, and platform commits:

- Issue key first when available: `SOFTDEV-126 fix(auth): remove stale identity links on relink`
- Conventional type/scope when useful: `docs(workflow): standardize Linear and GitHub conventions`
- Detailed body for non-trivial work: what changed, why, verification, follow-ups, references.
- Reference related tickets explicitly with `Refs ...`.
- Avoid vague subjects like `Changes`, `Fix migration`, or overly compressed subject-only commits for multi-file work.

## Subject Format

Prefer one of these:

```text
<ISSUE-KEY> <type>(<scope>): <imperative summary>
<type>(<scope>): <imperative summary>
<imperative summary>
```

Rules:

- Keep the subject under about 72 characters when practical.
- Use imperative mood: `Add`, `Fix`, `Document`, `Stabilize`, `Harden`, `Align`.
- Use a scope for clarity on multi-area repos: `docs`, `auth`, `db`, `workflow`, `supabase`, `cloudflare`, `cms`, `web`, `mobile`, `agent`.
- Include the issue key first if the branch, tracker, Linear ticket, PR, or task clearly identifies one.
- Use `[skip ci]` only for documentation/tracker-only commits when intentionally skipping CI.

## Body Format

For non-trivial changes, include a body. Default shape:

```text
<ISSUE-KEY> <type>(<scope>): <imperative summary>

Context:
- Why this change exists.
- Any previous blocker or user decision it addresses.

Changes:
- Concrete file/module behavior changed.
- Docs/config/secrets/tracker updates when relevant.
- Explicitly note what was intentionally not changed.

Verification:
- Command/check: result.
- CI/preview/deploy status when applicable.

Refs:
- <ISSUE-KEY>
- PR #<number> or docs/source links when useful.
```

Use shorter bodies for small edits, but still include `Verification:` for code/config changes.

## Required Content By Change Type

- **Code changes:** behavior changed, touched surface, tests/build/lint/typecheck.
- **Database/backend ops:** target project/org/ref, safety boundary, whether migrations/data/schema were or were not changed, verification query/status.
- **Cloud/deployment:** provider account/project, affected workflow/worker/domain, deploy/preview status, docs consulted when relevant.
- **Docs/tracker-only:** documents updated and why future agents need the new context.
- **Security/secrets:** never include secret values; say which stores were updated and how verified.

## Before Committing

1. Run `git status --short` and inspect staged files.
2. Use `git diff --cached --check`.
3. Redaction scan when touching env/secrets/backend docs:

```bash
git diff --cached | rg -n 'sb_secret_|service_role.*eyJ|postgresql://[^<]|password=|SUPABASE_SERVICE_ROLE_KEY=.*eyJ|DATABASE_URL=.*postgresql' || true
```

4. Make sure unrelated user changes are not staged.
5. Write a message that future agents can understand without chat history.

## Before Merging Or Closing PRs

Use the `pr-merge-readiness-gate` skill. Do not merge or close a PR until unresolved review threads and automated Codex/agent/bot comments have been inspected, with code quality, security, vulnerability, CI, deployment, and missing-test findings either fixed or explicitly dispositioned.

## Anti-Patterns

- `Changes`
- `Update files`
- `Fix stuff`
- Subject-only commits for multi-file infrastructure/backend changes.
- Mentioning private chat discussion instead of the actual task/result.
- Including secrets, raw tokens, database passwords, or private key material.
