---
name: pr-merge-readiness-gate
description: Use before closing, merging, marking ready, or recommending merge of any pull request. Requires checking unresolved review threads, automated Codex/agent/bot comments, code quality findings, security/vulnerability warnings, CI/deploy status, and documenting any residual risk before merge or closure.
---

# PR Merge Readiness Gate

Use this skill before any PR is merged, closed, marked ready, or recommended as ready.

## Required Checks

1. Resolve the PR and branch context.
2. Inspect status checks and required checks:
   - CI
   - lint/type/build/test
   - deployment/preview smoke checks
   - security scans when present
3. Inspect review state:
   - requested changes
   - unresolved review threads
   - stale approvals after new commits
4. Inspect automated comments from:
   - Codex
   - Claude or other coding agents
   - GitHub Copilot
   - CodeQL, Dependabot, Snyk, Semgrep, Sonar, Renovate, or similar bots
   - custom CI/security/deploy bots
5. Treat any automated comment as blocking when it mentions:
   - vulnerability, exploitability, injection, auth, RLS, secrets, data exposure
   - failing tests, broken builds, type errors, lint errors
   - deploy/runtime regressions
   - code quality issues that affect correctness, maintainability, or safety
   - missing tests for risky changes
6. Confirm each blocking item is either:
   - fixed and verified,
   - explicitly non-applicable with a concrete reason, or
   - intentionally deferred with owner approval and documented risk.

## GitHub CLI Checklist

Use these commands when working locally:

```bash
gh pr view <pr> --json url,state,isDraft,mergeable,reviewDecision,statusCheckRollup,reviews,comments
gh pr checks <pr>
gh api repos/<owner>/<repo>/pulls/<pr>/comments --paginate
gh api repos/<owner>/<repo>/issues/<pr>/comments --paginate
gh api graphql -f query='
query($owner:String!, $repo:String!, $number:Int!) {
  repository(owner:$owner, name:$repo) {
    pullRequest(number:$number) {
      reviewThreads(first:100) {
        nodes {
          isResolved
          comments(first:20) {
            nodes {
              author { login }
              body
              url
            }
          }
        }
      }
    }
  }
}' -F owner=<owner> -F repo=<repo> -F number=<pr>
```

If the repo has many comments, search for automated concern terms:

```bash
gh api repos/<owner>/<repo>/issues/<pr>/comments --paginate \
  --jq '.[] | select((.user.login|test("bot|codex|copilot|claude|agent|codeql|dependabot|snyk|semgrep|sonar|renovate";"i")) or (.body|test("security|vulnerab|quality|test|lint|build|type|deploy|risk|secret|auth|injection|rls";"i"))) | {author:.user.login,url,body}'
```

## Output Before Merge/Close

Report:

- PR URL and latest commit.
- Check status summary.
- Review-thread status.
- Automated comments inspected and any actionable findings.
- Fixes or documented non-applicability.
- Residual risk.
- Clear recommendation: ready, not ready, or ready only with explicit owner acceptance.

Never merge or close a PR when unresolved blocking automated findings remain unless the user explicitly accepts the documented risk.
