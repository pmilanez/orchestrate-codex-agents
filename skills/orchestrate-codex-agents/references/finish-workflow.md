# Finish Workflow

Use `orch:finish` only after the user explicitly authorizes merge/sync for the current task.

This workflow is allowed to mutate GitHub and git state only within the authorized task branch and target branch. It must not start the next backlog task.

## Required Sequence

1. Load `.context/orchestrator/state.json`, `<TASK_DIR>/pr.md`, and `<TASK_DIR>/final-review.md`.
2. Confirm explicit user authorization is present in the current conversation or `.context/orchestrator/decisions.md`.
3. Re-run the full PR readiness gate:

```bash
<SKILL_DIR>/scripts/check_pr_readiness.sh <pr-number-or-url> --repo <owner/repo>
```

4. If the gate fails, stop in `blocked` and update `<TASK_DIR>/final-review.md`, `<TASK_DIR>/pr.md`, and `state.json`.
5. Merge the PR using the repository's allowed merge method. Do not assume squash is allowed.
6. Fetch the target branch and sync local state without destroying unrelated user changes.
7. Verify the workspace is aligned with the remote target branch.
8. Update `.context` and report `merged_synced`.

## Sync Rules

Before changing branches, inspect worktrees:

```bash
git worktree list
git status --short --branch
```

If the current worktree cannot switch to `main` because another worktree owns it, sync through the actual `main` checkout or report the exact blocker. Do not use destructive commands such as `git reset --hard` unless the user explicitly authorized exact remote alignment.

The preferred final evidence is:

```bash
git fetch origin main --prune
git rev-parse HEAD
git rev-parse origin/main
git status --short --branch
```

For a task worktree that remains on its feature branch after merge, `HEAD == origin/main` is only required if the branch was fast-forwarded or checked out to main. Otherwise record the merged commit, target branch SHA, and why the worktree remains on the feature branch.

## Required Artifact Updates

Update:

- `<TASK_DIR>/pr.md`: PR state, merge commit, target branch SHA, merge method, final checks/threads evidence.
- `<TASK_DIR>/final-review.md`: final gate result and merge/sync evidence.
- `.context/orchestrator/state.json`: status `merged_synced`, completed task id, PR URL, merge commit, target branch SHA, and next command `orch:next`.
- `.context/orchestrator/decisions.md`: user merge authorization and timestamp.

## Final Response Shape

```text
status: merged_synced
current_task:
pr_url:
merge_commit:
target_branch:
target_sha:
sync_state:
context_files:
verification:
next_command: orch:next
blockers:
```
