# AGENTS.md

Repository for the `orchestrate-codex-agents` Codex skill.

## Scope

This repo packages a reusable global skill. Keep the installable skill under:

```text
skills/orchestrate-codex-agents
```

Do not put repo-level README, planning docs, or contributor notes inside the skill directory unless they are essential to the skill runtime.

## Working Rules

- Keep `SKILL.md` concise; move details to one-level `references/` files.
- Prefer deterministic shell scripts for install/verify mechanics.
- Preserve progressive disclosure: metadata first, short skill body second, references only when needed.
- Do not add speculative Conductor API code until an actual public API or local integration contract exists.
- When Conductor APIs become available, add an adapter behind a documented fallback to Codex-native subagents and `.context`.
- Keep changes surgical and avoid duplicating instructions across `SKILL.md`, references, and README.

## Verification

Run before calling changes complete:

```bash
./scripts/verify.sh
```

If you change the installed local copy manually, sync back or reinstall:

```bash
./scripts/install-local.sh
```

## Conductor Import

This repo has a `conductor.json` so it can be added to Conductor as a normal repository. There is no long-running app server; the run script is a verify smoke.

## Engineering Bar

Follow the same principles the skill enforces:

- reuse existing code and scripts;
- keep changes minimal and intentional;
- avoid overengineering and speculative abstractions;
- no duplicate instructions unless there is a clear reader-specific reason;
- verify with evidence before completion claims.
