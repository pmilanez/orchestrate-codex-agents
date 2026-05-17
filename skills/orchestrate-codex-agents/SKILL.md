---
name: orchestrate-codex-agents
description: Use when a Codex session must act as a long-running orchestrator for backlog execution, Conductor workspaces, subagents, implementation/review loops, PR readiness, merge/sync finishing, or commands like orch:init, orch:next, orch:finish, orch:status, orch:review, /orch:init, /orch:next, /orch:finish.
---

# Orchestrate Codex Agents

## Purpose

Run a workspace-level orchestrator that delegates bounded work to Codex subagents while keeping durable task state in `.context`, so the orchestrator context stays small.

This skill uses Codex multi-agent tools when available: `spawn_agent`, `send_input`, `wait_agent`, `resume_agent`, and `close_agent`.

## Command Shortcuts

Treat these as conversational shortcuts, not guaranteed built-in slash commands:

Primary user flow:

- `orch:init` or `/orch:init`: initialize or migrate `.context/orchestrator`.
- `orch:next` or `/orch:next`: execute the next backlog task through plan, implementation, review, fix, PR, and final gate; stop when the PR is clean and awaiting user merge authorization.
- `orch:finish` or `/orch:finish`: after explicit user merge authorization, re-run the final gate, merge, sync with the target branch, and update `.context`.

Support/diagnostic commands:

- `orch:status` or `/orch:status`: report current task, agents, PR/checks, blockers, and next action.
- `orch:review` or `/orch:review`: support command to re-audit spec, plan, diff, tests, PR, CI, merge state, and thread-aware review comments without starting or finishing a task.
- `orch:resume` or `/orch:resume`: reload `.context/orchestrator/state.json` and continue from the recorded state.

If a UI rejects unknown slash commands, use the non-slash form.

## Core Rules

- Keep user involvement low, but stop for product decisions, credentials, destructive git actions, ambiguous scope, or merge approval unless already authorized.
- `orch:finish` requires explicit user merge authorization. `orch:next` and `orch:review` must not merge.
- Route each phase through the best available skill before dispatching work. See `references/skill-routing.md`.
- Enforce the engineering values in `references/engineering-values.md`: reuse, simplicity, surgical scope, TDD, no duplicate code, no speculative abstractions, no dead code.
- Do not dump subagent logs into the main context. Ask subagents to write artifacts under `.context/tasks/<task-id>/` and return only a short final summary.
- Delegate only bounded work with clear ownership. Avoid two workers writing the same files.
- Workers must read repo instructions (`AGENTS.md`, and repo-local context such as `make agent-context` when present) before planning.
- Every implementation task starts plan-only: no edits until the orchestrator approves the worker plan.
- Use reviewer subagents read-only unless explicitly sending fixes back to the worker.
- Close subagents once their output has been captured.
- Before declaring done, verify the repo-relevant gate or report exactly what could not be verified.
- Before any `merge_ready: yes` or "ready to merge" claim, run the PR readiness gate in `references/pr-readiness-gate.md`.

## Workspace State

Run `scripts/init_orchestration.sh` from the repo/workspace root when state is missing. Store:

```text
.context/
  orchestrator/
    backlog.md
    state.json
    decisions.md
    agent-protocol.md
  tasks/
    T001-short-slug/
      spec.md
      plan.md
      approval.md
      implementation-report.md
      review.md
      fix-report.md
      pr.md
```

Use `references/task-state-machine.md` for statuses and gate meanings. Use `references/skill-routing.md` before choosing workers/reviewers. Use `references/role-prompts.md` for subagent prompts.

## Workflow

1. **Init or resume**: load `.context/orchestrator/state.json`; if absent, initialize it and migrate any existing backlog from the conversation into `.context/orchestrator/backlog.md`.
2. **Select task**: choose the next unblocked backlog item. Create `.context/tasks/<task-id>/spec.md` with scope, acceptance criteria, verification, ownership, and stop conditions.
3. **Route skills**: read `references/skill-routing.md` and list required skills in the task artifact before spawning agents.
4. **Plan worker**: spawn a worker for plan-only. The worker writes `plan.md` and returns a short summary. Do not pass full backlog unless necessary.
5. **Approve plan**: review `plan.md` against `spec.md`, update `approval.md`, then `send_input` approval or required changes.
6. **Implement**: worker edits only approved scope, tests first where behavior changes, and writes `implementation-report.md`.
7. **Review**: spawn reviewer read-only with paths to spec/plan/report plus `git diff origin/main...`. Reviewer writes `review.md`.
8. **Fix loop**: send actionable findings to worker; worker writes `fix-report.md`; repeat review if risk remains.
9. **PR gate**: open/update PR when local verification passes. Record URL/checks in `pr.md`; this means the PR exists, not that it is merge-ready.
10. **Orchestrator final review**: run the same checks documented for `orch:review` plus `references/pr-readiness-gate.md`. Stop at `merge_ready` and wait for user authorization.
11. **Finish after approval**: on `orch:finish`, use `references/finish-workflow.md` to re-run the readiness gate, merge, sync with the target branch, and update all control files.
12. **Advance**: after `merged_synced`, close agents and wait for the user or run the next task if explicitly authorized.

## Context Discipline

Default final outputs from workers/reviewers must be compact:

```text
status:
skills_used:
files_changed:
verification:
artifact_paths:
blockers:
next_needed:
```

The orchestrator should read only the artifact needed for the next decision. Use `git diff --stat`, targeted `git diff -- <file>`, and task files instead of loading entire transcripts.

## Resources

- `references/task-state-machine.md`: task statuses, gates, and merge policy.
- `references/pr-readiness-gate.md`: mandatory thread-aware GitHub PR readiness gate before merge-ready claims.
- `references/finish-workflow.md`: merge, target-branch sync, and post-merge `.context` update protocol.
- `references/skill-routing.md`: when to use Superpowers and frontend/design skills.
- `references/engineering-values.md`: user engineering guardrails to enforce in plans and reviews.
- `references/role-prompts.md`: copy-ready prompt templates for planner, worker, reviewer, and PR verifier.
- `references/context-discipline.md`: rules for keeping the orchestrator context small.
- `scripts/init_orchestration.sh`: creates durable `.context` state without overwriting existing artifacts.
- `scripts/check_pr_readiness.sh`: read-only GitHub PR readiness check for checks, merge state, draft state, and review threads.
- `scripts/validate_task_files.sh`: validates the minimum task artifact shape.
