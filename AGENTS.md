# AGENTS.md

Instructions for every AI coding agent working on Speedometer, a small native iPhone app (Swift, SwiftUI) that shows how
fast its user is moving: the current speed, and the minimum, average and maximum of the last minutes.

**The documentation is the source of truth**: [DOCUMENTATION.md](DOCUMENTATION.md) is its index, `docs/` its pages. The
files of the agent configuration point to the pages and never copy them: when one needs changing, change the page.

| What | Where | Loaded |
|---|---|---|
| Instructions | `AGENTS.md` and the index of the documentation, imported by `CLAUDE.md` | always |
| Rules | `.claude/rules/` | when a file matching their `paths:` is opened |
| Skills | `.claude/skills/` | when the task matches, or typed as `/name` |
| Agents | `.claude/agents/` | when a task is handed to a separate context |
| Permissions, hooks | `.claude/settings.json` | always |

How to change any of them: `.claude/README.md`.

## Commands

```bash
swift test --package-path Packages/SpeedKit                                    # the calculation, on the Mac
xcodebuild -scheme Speedometer -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO -quiet build    # the app
swift format lint -r --configuration .swift-format App Packages/SpeedKit/Sources Packages/SpeedKit/Tests tools
swift tools/check-docs.swift                                                   # documentation and .claude/
```

They need neither a simulator nor an account. Running the app needs one or the other: say which was used, if any.

## Strict rules

**Precedence.** A written rule (`docs/`, this file, `.claude/rules/`) wins over the code around it. Apply it to your own
change, tell the user about the older violations you meet, and align them only if asked.

**Facts**
- A decision still open in [TODO.md](TODO.md#decisions) belongs to the user: ask, do not settle it in the code.
- Never claim that a speed is right on a real trip. You cannot move the device: say what a test or a command proved, and
  give the steps to check the rest.
- Never assume an API of Apple exists on iOS 18, the oldest supported: read its availability in the SDK.

**Product**
- **Light**: one screen, no dependency, no account. A feature nobody asked for is proposed, not added.
- **The position is not even read**: the speed is enough. No network, no analytics, no trip written to disk without asking
  the user.
- **No number rather than a false one.** An unknown speed is shown as unknown, never as 0: `.claude/rules/speed.md`.

**Code**
- `SpeedKit` holds the calculation and knows nothing of CoreLocation nor SwiftUI:
  [architecture](docs/project/architecture.md)
- Never delete or weaken a test to make a change pass: `.claude/rules/testing.md`

**Same change**
- The page of what changed, `TODO.md` and the version ([when it moves](docs/project/conventions.md#version)) move with
  the code. Keep a change to its subject.

**Git**
- Work goes on a branch and reaches `main` through a pull request: `/commit-and-pr`.
- Push or open a pull request only when the user asks.

## Rules

Claude Code loads a rule when it opens a matching file. A file seen only in a `git diff` loads nothing: open the rule
yourself.

| Subject | File |
|---|---|
| Swift: types, concurrency, comments, errors | `.claude/rules/swift.md` |
| Samples, filters, statistics, CoreLocation | `.claude/rules/speed.md` |
| Screen, texts, units | `.claude/rules/interface.md` |
| Tests | `.claude/rules/testing.md` |

## Skills

| When | Skill |
|---|---|
| Something wrong seen while using the app, on a trip or at a desk | `/fix-from-ride` |
| Review of the branch before it leaves the machine, or of a pull request | `/review-branch` |
| Commit, push, pull request | `/commit-and-pr` |
| Turn a correction of the user into a lasting rule (user only) | `/learn` |

## Agents

| Agent | For |
|---|---|
| `reviewer` | reads a branch with fresh eyes; started by `/review-branch` |

## Language

Code, comments, commits, documentation and this configuration are in English; texts of the app in French and English.
Answer the user in their language.
