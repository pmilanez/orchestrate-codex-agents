# Engineering Values

Apply these values to every plan, implementation, review, and PR gate.

## Core Mantra

The best line of code is the one you do not have to write. Reuse, simplify, test.

## Non-Negotiables

- Prefer existing code, helpers, patterns, and local APIs over new abstractions.
- Keep changes surgical: every changed line must trace to the approved task.
- Do not add features, configurability, extensibility, error handling, endpoints, UI states, or abstractions for hypothetical future needs.
- Do not duplicate code. Reuse or extract only when duplication is real and extraction is simpler than repetition.
- Do not refactor unrelated code, formatting, comments, or structure unless required for the task.
- Do not preserve unused code introduced by the task. Remove unused imports, variables, functions, files, and debug/console code.
- Preserve behavior unless the task explicitly changes it.
- Keep type safety intact. Avoid unnecessary casts, silent fallbacks, broad `any`, and swallowed errors.
- Match repo style even when a different style is personally preferable.
- Add tests for new logic or behavior changes when the repo has a test suite.
- Run the repo's named verification gate when one exists, or the narrowest defensible gate when broad gates are impractical.

## Plan and Review Checklist

For every task, the orchestrator and reviewers should ask:

- Does this already exist?
- Is there duplicated code?
- Can this be simpler?
- Is any code speculative?
- Did the implementation touch unrelated files?
- Did it follow existing repo patterns?
- Did it leave dead/debug code?
- Is verification fresh and relevant?
- Is any external review feedback still valid against current code?

## Pushback Policy

Push back or stop when a worker, reviewer, or external tool proposes:

- broad redesign for a narrow task;
- generic "proper architecture" without current need;
- extra persistence, flags, settings, APIs, retries, or fallbacks not required by the approved spec;
- large refactors hidden inside feature work;
- changes that cross repo/module ownership boundaries without explicit approval.
