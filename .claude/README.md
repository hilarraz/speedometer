# The agent configuration

Versioned with the project. Yours alone, and ignored by git: `settings.local.json` in this folder and `CLAUDE.local.md`
at the root.

## Which file for what

| You want... | Write |
|---|---|
| a fact or a rule of the project | the page of `docs/` on its subject; the files here only point to it |
| something a machine can check | a test, or a check in `tools/check-docs.swift` |
| something that must never happen | a hook or a permission, `.claude/settings.json` |
| what to know when touching some files | a rule: `.claude/rules/<name>.md` |
| the steps of a task that comes back | a skill: `.claude/skills/<name>/SKILL.md` |
| a job that needs fresh eyes or a lot of reading | an agent: `.claude/agents/<name>.md` |
| what every session must know | `AGENTS.md`, sparingly |

After a session with corrections, type `/learn`: it sorts them this way and proposes the wording.

## Writing them

- **Say it once.** Point to the page, with its heading when it helps.
- **Short.** Every line is read each time the file loads. What the agent would do anyway is not written.
- **Not before it is needed.** The app is small: a skill is written the second time a task comes back.
- **A rule** has `paths:`, the globs of the files that load it. Without it, it loads in every session.
- **A skill** has the name of its folder. Its description starts with "Use" and says when, in the words the user would
  say. Started by the user only: `disable-model-invocation: true`.
- **An agent** starts with an empty context: say what to read, what it may not do, and what to return.
- Add its line to the tables of `AGENTS.md`.

`swift tools/check-docs.swift` checks all of this, and that the files named here exist.

## The hook

`guard-main.sh` asks before a commit made on `main`. It watches the tools of Claude Code, not another terminal.
