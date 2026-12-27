# Conventions

How the code is written, what is tested, and what must pass before a commit.

## Writing code

- **English** for code, comments, commits and documentation. Texts of the app are in a String Catalog, in French and in
  English, never in the code.
- **Metres per second and seconds inside, km/h or mph on the screen only.** The name of a raw value says its unit:
  `metersPerSecond`.
- **No dependency**: Foundation, CoreLocation and SwiftUI are enough.
- **Format**: `.swift-format`, 4 spaces and lines up to 120 characters. The tool comes with Xcode.

## Tests

Swift Testing, in `SpeedKit`: that is where every rule is. The trips are invented, written second by second with `Trip`:
cleaner than real ones, whose errors follow one another. A bug seen on the road is written down as the samples that
trigger it.

## Before a commit

The commands of [AGENTS.md](../../AGENTS.md#commands), all of them, without an error nor a warning.

## Version

`MARKETING_VERSION` of the Xcode project, `MAJOR.MINOR.PATCH`, moved once per branch, by its highest change:

| Change | Bump |
|---|---|
| Something new for the user: a vehicle, a figure, a setting | MINOR |
| A fix or a tweak of what is there, a filter included | PATCH |
| Nothing a user sees: refactoring, tests, documentation, agents | none |

`1.0.0` is the first version given to someone else.
