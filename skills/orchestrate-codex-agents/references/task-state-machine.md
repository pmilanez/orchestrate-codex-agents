# Task State Machine

Use one task directory per backlog item: `.context/tasks/<task-id>/`.

## Statuses

- `backlog`: recorded but not selected.
- `spec_ready`: `spec.md` exists with scope, acceptance criteria, verification, and stop conditions.
- `planning`: worker is producing `plan.md` and must not edit code.
- `plan_review`: orchestrator is checking `plan.md`.
- `approved`: `approval.md` authorizes implementation.
- `implementing`: worker is editing approved scope.
- `implemented`: `implementation-report.md` exists and local verification was attempted.
- `reviewing`: reviewer is checking spec/plan/diff/tests read-only.
- `fixing`: worker is addressing actionable review findings.
- `pr_ready`: PR exists and local gates are recorded. This is not merge-ready.
- `pr_ready_checks_green`: PR checks are green, but the full thread-aware PR readiness gate has not necessarily passed.
- `final_review`: orchestrator checks spec compliance, code quality, CI, PR comments, and merge readiness.
- `merge_ready`: `references/pr-readiness-gate.md` passed and only explicit user merge authorization remains.
- `finishing`: user authorized merge and `orch:finish` is revalidating, merging, syncing, and updating `.context`.
- `merged_synced`: PR was merged, target branch sync was verified, and task/control artifacts were updated.
- `merged`: legacy status; prefer `merged_synced` for completed PR tasks.
- `blocked`: external decision, credential, environment, conflict, or safety issue prevents progress.

## Minimum Gates

Before implementation:
- `spec.md` has in-scope/out-of-scope, files/modules likely owned, acceptance criteria, verification, and stop conditions.
- `plan.md` names concrete edits and tests.
- `approval.md` says approved or lists required changes.

Before PR:
- Worker reports changed files.
- Local verification is run or failure/blocker is documented.
- Reviewer findings are resolved or explicitly accepted by orchestrator.

Before merge:
- PR URL and base/head are known.
- PR head was freshly re-fetched.
- PR is not draft.
- `mergeStateStatus` is `CLEAN`.
- CI/checks are passing or explicitly waived by user.
- GitHub review threads were checked through GraphQL.
- Active unresolved review threads count is `0`, or unresolved threads are intentionally waived by the user with explanation.
- Diff still matches the approved spec and plan.
- `pr.md`, `final-review.md`, and `.context/orchestrator/state.json` reflect the latest remote PR state.

After merge:
- User merge authorization is recorded in `.context/orchestrator/decisions.md`.
- PR state is `MERGED` or equivalent evidence is recorded.
- Merge commit and target branch SHA are recorded.
- Target branch sync is verified or a precise non-destructive sync blocker is recorded.
- `state.json` status is `merged_synced` and `next_command` is `orch:next`.

## Stop Conditions

Stop and ask the user when:
- Scope changes product behavior beyond the approved spec.
- Credentials, production data, payment/financial/legal risk, or destructive git operations are required.
- Two agents modified overlapping files in incompatible ways.
- A merge is requested without explicit user authorization for this workflow.
- Target branch sync would require destructive git operations that were not explicitly authorized.
