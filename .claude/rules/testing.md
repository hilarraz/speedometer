---
paths:
  - "Packages/SpeedKit/Tests/**/*.swift"
---

# Tests

Swift Testing (`@Test`, `#expect`), no mock library. What is tested: `docs/project/conventions.md#tests`.

- **A bug fix starts with the test that fails** for the reason reported. Run it, see it fail, then fix.
- **A trip is written with `Trip`**: `drive`, `stop`, `silence`. Read it before writing a helper.
- **Break the rule to see the test fail.** An average of 100 and 60 is 80 with or without the tunnel between them.
- **The name is a sentence of the trip**: `aTunnelIsNotCountedInTheAverage`.
- **An expected value is worked out by hand** in the test, with its tolerance and why. Never copied from what the code
  gave.
- **A rule true for every vehicle** is one test over `Vehicle.allCases`.
- **No clock, no `sleep`, no randomness without a seed.**

A test is removed only with the code it covers. One that breaks tells a bug or a rule that changed: if the rule changed,
say so and change the expected value, never the tolerance alone.
