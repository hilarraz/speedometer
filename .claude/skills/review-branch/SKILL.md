---
name: review-branch
description: "Use before a branch is pushed, or when the user asks for a review of their changes, of another branch or of a pull request (\"review the PR 12\"). Bugs, false speeds, concurrency, privacy, broken rules of the project. Run by /commit-and-pr."
argument-hint: "[branch | pull request number]"
---

# review-branch

The review is made by the `reviewer` agent, with fresh eyes. This session says what to read and passes the report on.

## 1. What is reviewed

| Asked | Head | Base |
|---|---|---|
| nothing, from a branch | the current branch, what is not committed included | `main` |
| nothing, from `main` | ask which one | |
| a branch | that one | `main` |
| a pull request | `git fetch origin pull/<n>/head`, then the commit of `FETCH_HEAD` | `origin/` and `baseRefName` of `gh pr view <n>` |

## 2. Run

Give the `reviewer` agent the head and the base. Nothing else: not what the branch is meant to do, not what you think of
it.

## 3. Report

The report of the agent as it came, and whether the commands of `AGENTS.md` were run on that head. Before fixing a
finding, check it in the code.
