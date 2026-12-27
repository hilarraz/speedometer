# Speedometer: documentation

How the app works out a speed, how it is built, and the rules to follow. Everything left to decide or to do is in
[TODO.md](TODO.md).

## What to read

Read the pages of a task whole, before touching its subject.

| You want to | Read |
|---|---|
| touch anything about a speed: where it comes from, filters, vehicles, minimum, maximum, average | [measuring a speed](docs/speed/measuring.md) |
| know where a piece of code goes | [architecture](docs/project/architecture.md) |
| write code, test, commit, move the version | [conventions](docs/project/conventions.md) |

## Keeping it true

- **In the same change as the code.**
- **What is, not what was.** No date, no "now", no "fixed": git tells the history. What is left goes to
  [TODO.md](TODO.md).
- **Said once.** Another page links to it.
- **The rule first, then its reason** when it would surprise.

`swift tools/check-docs.swift` fails on a link or a heading that leads nowhere, on a page missing from this index and on
a file named here that does not exist.
