# Orchestrate Codex Agents

Reusable Codex skill for running a workspace-level orchestrator that coordinates subagents through backlog execution, implementation, review, PR readiness, and merge gates.

The skill is designed for Conductor workspaces, but it is intentionally Codex-native today: it uses Codex subagent tools and durable `.context` files. When Conductor exposes public APIs for workspace tabs, review sessions, model selection, or visual status, this repo is the place to add that integration.

## What It Does

- Keeps orchestrator state in `.context/orchestrator`.
- Stores task artifacts in `.context/tasks/<task-id>/`.
- Dispatches bounded planner, worker, reviewer, and PR verifier subagents.
- Routes work through Superpowers, frontend/design, GitHub, and debugging skills when relevant.
- Enforces simple, surgical engineering: reuse existing code, avoid duplication, avoid speculative abstractions, test behavior changes, and verify before completion claims.

## Skill Location

The installable skill lives at:

```text
skills/orchestrate-codex-agents
```

## Local Install

From this repo root:

```bash
./scripts/install-local.sh
```

This syncs the skill into:

```text
~/.codex/skills/orchestrate-codex-agents
```

## Verify

```bash
./scripts/verify.sh
```

This validates the skill shape and shell scripts.

## Usage

In a Codex session inside any workspace:

```text
Use orchestrate-codex-agents. orch:init
```

Then, after a backlog/spec exists:

```text
Use orchestrate-codex-agents. orch:next
```

After `orch:next` stops at a clean PR and you approve merge:

```text
orch:finish
```

The happy path has three user commands: `orch:init`, `orch:next`, and `orch:finish`.

Support/diagnostic shortcuts:

```text
orch:status
orch:review
orch:resume
```

The `/orch:*` aliases are documented in the skill, but Codex custom slash commands are not treated as a stable extension point yet. Prefer the non-slash form.

## PR Readiness

`orch:next` must run the final gate before stopping at merge-ready. The gate is thread-aware: it checks the latest PR head, draft state, `mergeStateStatus`, status checks, and GitHub review threads through GraphQL.

Use `orch:review` only as a support command when you want to re-audit an existing PR state without starting or finishing a task.

The bundled helper is read-only:

```bash
skills/orchestrate-codex-agents/scripts/check_pr_readiness.sh <pr-number-or-url> --repo <owner/repo>
```

Even when the gate passes, merge still requires explicit user authorization.

## Finish Flow

Use `orch:finish` only after the user approves merge. It re-runs the final PR gate, merges, syncs the target branch when safe, updates `.context`, and stops with `next_command: orch:next`.

## Conductor Roadmap

Current mode:

- Codex subagents run inside the current workspace.
- `.context` is the durable coordination layer.
- GitHub state is checked through `gh` or GitHub tools.

Future Conductor API mode:

- create or attach visible Conductor agent tabs;
- select agent type/model/profile per role;
- start Conductor review sessions;
- stream subagent status into the Conductor UI;
- read workspace checks/PR state through Conductor APIs;
- keep `.context` as the portable fallback state layer.
