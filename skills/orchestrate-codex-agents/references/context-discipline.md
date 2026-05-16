# Context Discipline

The orchestrator should manage state, not absorb every detail.

## Defaults

- Keep backlog, specs, plans, reports, reviews, and PR data in `.context`.
- Pass subagents file paths and contracts, not long pasted history.
- Ask subagents to write artifacts and return compact summaries.
- Read only the artifact needed for the next gate.
- Prefer `git diff --stat`, targeted `git diff -- <path>`, and file/line reads over full diffs.

## Main Context Should Contain

- Current task id and status.
- Decision needed now.
- PR URL/check state when relevant.
- Blockers and user decisions.

## Main Context Should Not Contain

- Full subagent transcripts.
- Full CI logs unless diagnosing a failure.
- Whole backlog after it is saved to `.context`.
- Large diffs when targeted reads are enough.

## Compaction

If the main thread grows long, run or suggest `/compact` after state is persisted. Before compaction, ensure `state.json`, current task artifacts, and PR metadata are current.
