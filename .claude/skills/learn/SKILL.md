---
name: learn
description: "Turns what the user corrected during the session into a lasting rule of the project."
argument-hint: "[what to remember]"
disable-model-invocation: true
---

# learn

Make a correction last: the next session must not need it again.

## 1. Gather

`$ARGUMENTS` if given. Otherwise read the session again: what the user refused, corrected, repeated or had to explain.
Keep a lesson only if it is:

- **true beyond this task**, and not already written (search `docs/`, `AGENTS.md`, `.claude/`);
- **checkable**: someone reading a diff can tell whether it is followed;
- **sourced**: what the user said, or a bug that really happened.

It was written and you missed it? Move it or sharpen it, do not repeat it.

## 2. Give it the strongest home that fits

| The lesson | Home |
|---|---|
| can be checked by a machine | a test of `SpeedKit`, or `tools/check-docs.swift` |
| must never happen, whatever the agent thinks | a hook or a permission of `.claude/settings.json` |
| is a rule or a fact of the project | the page of `docs/` on its subject |
| is about files of one kind | `.claude/rules/` |
| is a step or a trap of one kind of task | the skill of that task |
| holds for every task | `AGENTS.md`, if it earns its place in every session |
| is a preference of this user alone | the memory of the agent, not the repository |

## 3. Propose, then write

Show each lesson with its source, its home and its exact wording, and wait for the user's choice. Then write one sentence
saying what to do, remove what it replaces, and run `swift tools/check-docs.swift`.
