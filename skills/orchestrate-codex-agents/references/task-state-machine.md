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
- `pr_ready`: PR exists and local gates are recorded.
- `final_review`: orchestrator checks spec compliance, code quality, CI, PR comments, and merge readiness.
- `merged`: task merged or otherwise completed.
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
- CI/checks are passing or explicitly waived by user.
- Review comments are resolved or intentionally left with explanation.
- Diff still matches the approved spec and plan.

## Stop Conditions

Stop and ask the user when:
- Scope changes product behavior beyond the approved spec.
- Credentials, production data, payment/financial/legal risk, or destructive git operations are required.
- Two agents modified overlapping files in incompatible ways.
- A merge is requested without explicit user authorization for this workflow.
