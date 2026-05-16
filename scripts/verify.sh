#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skill_dir="$repo_root/skills/orchestrate-codex-agents"
validator="${CODEX_HOME:-$HOME/.codex}/skills/.system/skill-creator/scripts/quick_validate.py"

if [ ! -f "$skill_dir/SKILL.md" ]; then
  echo "missing skill file: $skill_dir/SKILL.md" >&2
  exit 1
fi

if [ -f "$validator" ]; then
  python3 "$validator" "$skill_dir"
else
  echo "warning: skill validator not found at $validator; skipping structure validator" >&2
fi

find "$skill_dir/scripts" -type f -name "*.sh" -print0 | while IFS= read -r -d '' script; do
  bash -n "$script"
done

bash -n "$repo_root/scripts/install-local.sh"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
"$skill_dir/scripts/init_orchestration.sh" "$tmpdir" >/dev/null
test -f "$tmpdir/.context/orchestrator/state.json"
test -f "$tmpdir/.context/orchestrator/backlog.md"

echo "verify passed"
