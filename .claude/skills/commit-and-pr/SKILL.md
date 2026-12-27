---
name: commit-and-pr
description: "Use for every commit, push and pull request of this repository, including a later push on an open pull request. The version bump and the documentation check live here."
argument-hint: "[commit | push | pr]"
---

# commit-and-pr

Go as far as the user asked, no further: a commit is not a push, a push is not a pull request.

## 1. The branch

`git status` and `git branch --show-current`. On `main`, create one first: `git switch -c <type>/<subject>`, with
`feat`, `fix`, `refactor`, `docs` or `chore`. Only the first commit of the repository is made on `main`.

Every changed file belongs to the subject. Leave the others out and say so: they may be the user's.

## 2. What moves with the code

- [ ] the pages describing what changed: `grep -rn 'Name' docs/ .claude/`
- [ ] `TODO.md`: done is removed, waiting for a trip is `[~]`
- [ ] the version, once per branch: `docs/project/conventions.md#version`
- [ ] French and English, when a text changed

## 3. The gates

1. The commands of `AGENTS.md` pass. Red: fix it, or stop and show it.
2. `/review-branch`, once, when the branch changes code and is about to leave the machine.

## 4. The commit

```
<What changed for the user or the project, in one line>, version X.Y.Z

<Why, and how when it is not obvious. The cause of the bug. What was proved, what is left to check on a trip.>
```

- In English, ending with `, version X.Y.Z` or `, no version bump (<why>)`. One commit per idea.
- Write the message through a quoted heredoc (`<<'EOF'`), or `$` and backquotes are eaten.
- Never `--no-verify`, never `git add -A` without having read `git status`.

## 5. Push and pull request, when asked

`git fetch origin`, bring `main` in if it moved, `git push -u origin <branch>`, then `gh pr create --base main`:

```markdown
## What changes

## Proof

<Tests added, a picture of the screen when it changed.>

## To check on a trip

- [ ] <vehicle, where, what must show>
```

Never rewrite a branch someone has reviewed. Never merge: the user does. Give the link and stop.
