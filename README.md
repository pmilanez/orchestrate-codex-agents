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

Other supported conversational shortcuts:

```text
orch:status
orch:review
orch:resume
```

The `/orch:*` aliases are documented in the skill, but Codex custom slash commands are not treated as a stable extension point yet. Prefer the non-slash form.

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
