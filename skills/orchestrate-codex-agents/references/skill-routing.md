# Skill Routing

Before each dispatch, list required skills in the task artifact and in the subagent prompt. If a named skill is unavailable in that session, the agent must say so and use the closest fallback.

## Always Consider

- `superpowers:using-superpowers`: first routing principle; relevant skills should be used before action.
- `superpowers:brainstorming`: required for new features, behavior changes, creative work, or underspecified product/design work before implementation. If the user already approved a backlog/spec, do not reopen broad brainstorming; use the approved artifact.
- `superpowers:writing-plans`: required when turning an approved spec into a multi-step implementation plan.
- `superpowers:subagent-driven-development`: preferred when executing an implementation plan with independent tasks in the current session.
- `superpowers:executing-plans`: fallback for executing a written plan without fresh subagent-per-task flow.
- `superpowers:test-driven-development`: required before implementation of features, bugfixes, refactors, or behavior changes unless user explicitly waives it.
- `superpowers:systematic-debugging`: required for bugs, test failures, CI failures, build failures, unexpected behavior, or repeated failed fixes before proposing a fix.
- `superpowers:requesting-code-review`: required after each meaningful task, before PR, and before merge.
- `superpowers:receiving-code-review`: required before applying reviewer, CodeRabbit, GitHub, or orchestrator feedback.
- `superpowers:verification-before-completion`: required before any completion, fixed, passing, PR-ready, or merge-ready claim.
- `superpowers:finishing-a-development-branch`: use after implementation is complete and verified when deciding PR/merge/cleanup.

## Frontend and Design

- `build-web-apps:frontend-app-builder`: use for new frontend apps, dashboards, visually driven UI, redesigns, restyles, hero sections, games, and concept-to-implementation fidelity work.
- `build-web-apps:frontend-testing-debugging`: use for rendered frontend QA, local dev server checks, UI regressions, responsive layout, interaction bugs, screenshots, and console/runtime errors.
- `build-web-apps:react-best-practices`: use when writing, reviewing, or refactoring React/Next.js components, pages, data fetching, or performance-sensitive code.
- `build-web-apps:shadcn`: use when `components.json` exists, shadcn/ui is in use, or the task touches shadcn components, registries, presets, blocks, forms, dialogs, sheets, cards, tables, or design-system composition.

## Other Common Routing

- `github:gh-address-comments`: use for unresolved GitHub PR review threads or requested changes.
- `github:gh-fix-ci`: use for failing GitHub Actions checks.
- `github:yeet`: use when publishing a local branch/PR is requested and the GitHub plugin is available.
- `internal-systems-debug`: use for Aro production/sandbox incidents, logs, read-only DB checks, provider failures, OTP/referral/journey/offer state mismatches, or webhook issues.
- `openai-docs`: use for OpenAI API/model/Codex docs, model choice, or current OpenAI behavior.

## Dispatch Requirements

Every worker/reviewer prompt should include:

```text
Required skill routing:
- Read the available skill list in your session.
- Use the skills that match this task before acting.
- Report skills_used in your final response and task artifact.
- If a required skill is unavailable, state the fallback used.
```

Do not use skills as ceremony. Use them to enforce gates: design approval before creative implementation, TDD before behavior changes, root-cause investigation before fixes, review before PR/merge, and evidence before completion claims.
