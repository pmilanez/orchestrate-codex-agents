#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: validate_task_files.sh .context/tasks/T001-short-slug" >&2
  exit 2
fi

task_dir="$1"
missing=0

for file in spec.md plan.md approval.md; do
  if [ ! -s "$task_dir/$file" ]; then
    echo "missing or empty: $task_dir/$file" >&2
    missing=1
  fi
done

if [ "$missing" -ne 0 ]; then
  exit 1
fi

echo "minimum task files present: $task_dir"
