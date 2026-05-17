#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: check_pr_readiness.sh <pr-number-or-url> [--repo owner/repo]" >&2
}

pr_arg=""
repo=""

while [ $# -gt 0 ]; do
  case "$1" in
    --repo)
      if [ $# -lt 2 ]; then
        usage
        exit 2
      fi
      repo="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 2
      ;;
    -*)
      echo "unknown option: $1" >&2
      usage
      exit 2
      ;;
    *)
      if [ -n "$pr_arg" ]; then
        echo "unexpected argument: $1" >&2
        usage
        exit 2
      fi
      pr_arg="$1"
      shift
      ;;
  esac
done

if [ -z "$pr_arg" ]; then
  usage
  exit 2
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "merge_ready: no"
  echo "blockers:"
  echo "- gh CLI not found"
  exit 2
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

view_args=(pr view "$pr_arg" --json url,number,isDraft,mergeStateStatus,reviewDecision,statusCheckRollup,headRefName,baseRefName,headRefOid)
checks_args=(pr checks "$pr_arg" --watch=false)
if [ -n "$repo" ]; then
  view_args+=(--repo "$repo")
  checks_args+=(--repo "$repo")
fi

if ! gh "${view_args[@]}" > "$tmpdir/pr.json" 2> "$tmpdir/pr-view.err"; then
  echo "merge_ready: no"
  echo "blockers:"
  sed 's/^/- gh pr view failed: /' "$tmpdir/pr-view.err"
  exit 2
fi

checks_exit=0
gh "${checks_args[@]}" > "$tmpdir/checks.txt" 2> "$tmpdir/pr-checks.err" || checks_exit=$?
if [ "$checks_exit" -ne 0 ] && [ ! -s "$tmpdir/checks.txt" ]; then
  echo "merge_ready: no"
  echo "blockers:"
  sed 's/^/- gh pr checks failed: /' "$tmpdir/pr-checks.err"
  exit 2
fi

if ! read -r owner name number < <(python3 - "$tmpdir/pr.json" "$repo" <<'PY'
import json
import re
import sys

path, repo = sys.argv[1], sys.argv[2]
with open(path, "r", encoding="utf-8") as f:
    pr = json.load(f)

url = pr.get("url") or ""
number = str(pr.get("number") or "")
owner = name = ""

match = re.match(r"https://github\.com/([^/]+)/([^/]+)/pull/([0-9]+)", url)
if match:
    owner, name, number = match.groups()
elif repo and "/" in repo:
    owner, name = repo.split("/", 1)

if not owner or not name or not number:
    sys.exit(1)

print(owner, name, number)
PY
); then
  echo "merge_ready: no"
  echo "blockers:"
  echo "- could not resolve pull request owner/repo/number"
  exit 2
fi

if [ -z "${owner:-}" ] || [ -z "${name:-}" ] || [ -z "${number:-}" ]; then
  echo "merge_ready: no"
  echo "blockers:"
  echo "- could not resolve pull request owner/repo/number"
  exit 2
fi

if ! gh api graphql \
  -f owner="$owner" \
  -f name="$name" \
  -F number="$number" \
  -f query='query($owner:String!, $name:String!, $number:Int!) { repository(owner:$owner, name:$name) { pullRequest(number:$number) { reviewThreads(first:100) { pageInfo { hasNextPage } nodes { isResolved isOutdated } } } } }' \
  > "$tmpdir/threads.json" 2> "$tmpdir/graphql.err"; then
  echo "merge_ready: no"
  echo "blockers:"
  sed 's/^/- reviewThreads GraphQL failed: /' "$tmpdir/graphql.err"
  exit 2
fi

python3 - "$tmpdir/pr.json" "$tmpdir/threads.json" "$tmpdir/checks.txt" <<'PY'
import json
import sys

pr_path, threads_path, checks_path = sys.argv[1], sys.argv[2], sys.argv[3]

with open(pr_path, "r", encoding="utf-8") as f:
    pr = json.load(f)
with open(threads_path, "r", encoding="utf-8") as f:
    threads_payload = json.load(f)
with open(checks_path, "r", encoding="utf-8") as f:
    checks_text = f.read().strip()

checks = pr.get("statusCheckRollup") or []
failed_checks = []
pending_checks = []
passed_checks = []

for check in checks:
    name = check.get("name") or check.get("context") or check.get("workflowName") or "unknown"
    state = (check.get("state") or "").upper()
    status = (check.get("status") or "").upper()
    conclusion = (check.get("conclusion") or "").upper()
    value = conclusion or state or status

    if value in {"SUCCESS", "NEUTRAL", "SKIPPED"}:
        passed_checks.append(name)
    elif value in {"PENDING", "EXPECTED", "QUEUED", "IN_PROGRESS", "REQUESTED", "WAITING"} or status in {"QUEUED", "IN_PROGRESS", "REQUESTED", "WAITING"}:
        pending_checks.append(name)
    else:
        failed_checks.append(f"{name}={value or 'UNKNOWN'}")

review_threads = (
    threads_payload.get("data", {})
    .get("repository", {})
    .get("pullRequest", {})
    .get("reviewThreads", {})
)
threads_unavailable = not isinstance(review_threads, dict) or "nodes" not in review_threads
thread_nodes = review_threads.get("nodes") or []
has_next_page = bool((review_threads.get("pageInfo") or {}).get("hasNextPage"))
unresolved_threads = [t for t in thread_nodes if not t.get("isResolved")]
active_unresolved_threads = [
    t for t in thread_nodes
    if not t.get("isResolved") and not t.get("isOutdated")
]

blockers = []
if pr.get("isDraft"):
    blockers.append("pr_is_draft")
if pr.get("mergeStateStatus") != "CLEAN":
    blockers.append(f"merge_state={pr.get('mergeStateStatus') or 'UNKNOWN'}")
if (pr.get("reviewDecision") or "") == "CHANGES_REQUESTED":
    blockers.append("review_decision=CHANGES_REQUESTED")
if failed_checks:
    blockers.append("failed_checks=" + ",".join(failed_checks))
if pending_checks:
    blockers.append("pending_checks=" + ",".join(pending_checks))
if active_unresolved_threads:
    blockers.append(f"active_unresolved_threads={len(active_unresolved_threads)}")
if has_next_page:
    blockers.append("review_threads_exceed_first_100")
if threads_unavailable or threads_payload.get("errors"):
    blockers.append("review_threads_unavailable")

merge_ready = not blockers

print(f"pr_url: {pr.get('url') or ''}")
print(f"base_ref: {pr.get('baseRefName') or ''}")
print(f"head_ref: {pr.get('headRefName') or ''}")
print(f"head_oid: {pr.get('headRefOid') or ''}")
print(f"is_draft: {str(bool(pr.get('isDraft'))).lower()}")
print(f"merge_state: {pr.get('mergeStateStatus') or ''}")
print(f"review_decision: {pr.get('reviewDecision') or ''}")
print(f"checks_total: {len(checks)}")
print(f"checks_passed: {len(passed_checks)}")
print(f"checks_failed: {len(failed_checks)}")
print(f"checks_pending: {len(pending_checks)}")
print(f"review_threads_checked: {len(thread_nodes)}")
print(f"unresolved_threads: {len(unresolved_threads)}")
print(f"active_unresolved_threads: {len(active_unresolved_threads)}")
print(f"merge_ready: {'yes' if merge_ready else 'no'}")
print("blockers:")
if blockers:
    for blocker in blockers:
        print(f"- {blocker}")
else:
    print("- none")

if checks_text:
    print("checks_raw:")
    for line in checks_text.splitlines():
        print(f"- {line}")

sys.exit(0 if merge_ready else 1)
PY
