# Review core

## Confidence

- 90-100: the path is read in the code, the trigger is named, the result is wrong
- 80-89: strong evidence, one assumption about the system or the device, said out loud
- under 80: not reported

## Severity

| Level | What |
|---|---|
| P0 | The position or a trip leaves the device, or is written without the user asking; a crash at launch |
| P1 | A false speed shown as true, wrong statistics, the position still read once the app no longer needs it |
| P2 | A written rule broken, a rare wrong result, a missing test on a rule of the calculation |
| P3 | A name, a duplication, a structure that will cost later |

## What to look for

**Calculation** (`docs/speed/measuring.md`)
- an unknown speed that becomes 0, or stays at its last value
- a time between two samples taken as constant, null or never negative
- an average of samples instead of an average over time; a window that is never emptied
- metres per second mixed with km/h; a rest that never ends once nobody listens

**System**
- an API newer than iOS 18 without what the older systems get instead
- a permission refused, reduced to an imprecise position, or changed while the app runs
- a `Task` nobody cancels; a state of the screen changed outside the main actor

**Same change**
- documentation, `TODO.md`, version or one of the two languages left behind
- a test removed or loosened

## Not findings

- What the compiler or the tests already report.
- Code the branch does not touch: in the summary, unless it is a P0.
- A danger nothing can trigger: name the input and the wrong result, or drop it.
- Another way to write code that is right.

## Report

Most severe first:

```
[P1] path/to/File.swift:120 - what is wrong, in one sentence (confidence 90)
  When: the samples or the steps that trigger it
  Then: the wrong result
  Rule: the page and heading, when it breaks one
  Fix: the change to make
```

Then a short summary: what the branch does, what only a real trip can show. "No findings" when there are none.
