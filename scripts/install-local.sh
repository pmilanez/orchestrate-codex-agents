#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_dir="$repo_root/skills/orchestrate-codex-agents"
target_dir="${CODEX_HOME:-$HOME/.codex}/skills/orchestrate-codex-agents"

if [ ! -f "$source_dir/SKILL.md" ]; then
  echo "missing skill source: $source_dir/SKILL.md" >&2
  exit 1
fi

mkdir -p "$(dirname "$target_dir")"
rsync -a --delete "$source_dir/" "$target_dir/"

echo "installed skill to $target_dir"
