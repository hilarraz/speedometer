---
paths:
  - "App/**/*.swift"
  - "Packages/**/*.swift"
---

# Swift

Conventions: `docs/project/conventions.md`. Where a piece of code goes: `docs/project/architecture.md`.

- **Data is a `struct`, `Sendable`, with `let` fields.** A closed set is an `enum`, read by a `switch` without `default`:
  a new vehicle then breaks the build where it must be handled.
- **What may be missing is an optional**, never `-1` or `0`. The negative values of CoreLocation become `nil` as soon as
  they come in.
- **Swift 6 concurrency, without a way around it**: no `@unchecked Sendable`, no `nonisolated(unsafe)`. What the screen
  shows is `@MainActor` and `@Observable`.
- **A `Task` belongs to a view or an object that cancels it.** A position still read after the screen has gone costs
  battery.
- **No `!` and no `try!`** outside tests.
- **Comments say why**: a limit of the system, a value chosen from a recording. Never the history of a change, never a
  `TODO`: open work goes in `TODO.md`.
- **An API newer than iOS 18**: `if #available`, with what the older systems get instead.
