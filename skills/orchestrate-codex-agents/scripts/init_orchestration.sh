#!/usr/bin/env bash
set -euo pipefail

root="${1:-$(pwd)}"
context_dir="$root/.context"
orch_dir="$context_dir/orchestrator"
tasks_dir="$context_dir/tasks"

mkdir -p "$orch_dir" "$tasks_dir"

if [ ! -f "$orch_dir/backlog.md" ]; then
  cat > "$orch_dir/backlog.md" <<'EOF'
# Backlog

Record backlog items here. Use one checkbox per task and include a stable task id when known.

- [ ] T001 - Define the next task
EOF
fi

if [ ! -f "$orch_dir/decisions.md" ]; then
  cat > "$orch_dir/decisions.md" <<'EOF'
# Decisions

Record user approvals, scope decisions, waivers, and merge authorization here.
EOF
fi

if [ ! -f "$orch_dir/agent-protocol.md" ]; then
  cat > "$orch_dir/agent-protocol.md" <<'EOF'
# Agent Protocol

- Subagents write durable artifacts under .context/tasks/<task-id>/.
- Subagent final replies stay compact: status, files changed, verification, artifacts, blockers, next needed.
- Planner and reviewer agents are read-only unless explicitly reassigned.
- Implementation starts only after approval.md exists for the task.
- Every dispatch lists required skills and asks the subagent to report skills_used.
- Workers and reviewers enforce reuse, simplicity, surgical scope, TDD, no duplicate code, and no speculative abstractions.
EOF
fi

if [ ! -f "$orch_dir/state.json" ]; then
  cat > "$orch_dir/state.json" <<'EOF'
{
  "current_task": null,
  "status": "initialized",
  "task_dir": null,
  "pr_url": null,
  "last_updated_by": "init_orchestration.sh"
}
EOF
fi

printf 'initialized orchestration state at %s\n' "$context_dir"
