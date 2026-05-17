# PR Readiness Gate

Use this gate before any `merge_ready: yes`, "ready to merge", or equivalent claim.

This gate is read-only. It does not resolve comments, push commits, update PRs, or merge.

## Required Checks

Run from the task workspace:

```bash
<SKILL_DIR>/scripts/check_pr_readiness.sh <pr-number-or-url> --repo <owner/repo>
```

The gate must verify:

- PR head/base and current head SHA.
- PR is not draft.
- `mergeStateStatus` is `CLEAN`.
- required PR checks are green.
- `reviewDecision` is not `CHANGES_REQUESTED`.
- GitHub review threads are checked through GraphQL.
- active unresolved review threads count is `0`.

If `gh`, `gh pr view`, `gh pr checks`, or GraphQL review-thread lookup fails, fail closed and do not call the PR ready.

## Required Artifacts

After running the gate, update:

- `<TASK_DIR>/pr.md` with fresh PR URL, head/base, draft state, merge state, check summary, and active unresolved thread count.
- `<TASK_DIR>/final-review.md` with the exact readiness evidence and blockers.
- `.context/orchestrator/state.json` with the current task status and next action.

Do not leave `.context` stale after CI, review threads, draft state, or merge state changes.

## Status Meaning

- `pr_ready`: PR exists and local gates are recorded. This is not merge-ready.
- `pr_ready_checks_green`: checks are green, but review threads and merge state still need the full gate.
- `merge_ready`: full PR readiness gate passed, and only explicit user merge authorization remains.
- `blocked`: any required check is failing or pending, PR is draft, merge state is not `CLEAN`, review decision is `CHANGES_REQUESTED`, active unresolved threads exist, or GitHub state cannot be fetched.

## Minimum Final Evidence

A final readiness claim must include:

```text
pr_url:
base_ref:
head_ref:
head_oid:
is_draft:
merge_state:
review_decision:
checks:
active_unresolved_threads:
merge_ready:
blockers:
artifact_paths:
```
