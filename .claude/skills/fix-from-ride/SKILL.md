---
name: fix-from-ride
description: "Use when the user reports something wrong seen while using the app, on a trip or at a desk: a speed that jumps, freezes, stays empty or differs from the dashboard, a wrong maximum or average, a permission problem, a crash. For something new, no skill is needed."
argument-hint: "[what was seen, in which vehicle]"
---

# fix-from-ride

From what was seen to a fix whose cause is proved. You cannot travel: the user is your eyes, the tests your legs.

## 1. Write the reports down

One line each: `n. vehicle | where (open road, tunnel, station, indoors) | seen | expected`

"Expected" is often the dashboard of the car, which reads a few km/h high on purpose. A small constant difference is not a
bug; the screen of a train or another app is a better witness.

Look for it in `TODO.md`: it may be one of the checks waiting for a trip. Ask only what changes the fix, in one message.

## 2. Find the layer before the line

| Seen | Start with |
|---|---|
| Always empty | The permission, precise position included, then what `App/Location/` receives |
| Empty while stopped | `stationary`: what iOS sends at rest, and whether `Speedometer#pause` was called |
| Frozen at the last speed | What makes a speed grow old, `stationary` |
| Jumps, a maximum nobody reached | The limits of the vehicle, then the smoothing |
| Slow to follow | The smoothing: the acceleration of the vehicle is too low |
| Wrong average or minimum | The holes, the stops, the window |
| Right figures, wrong display | `App/Views/`, the unit |

## 3. Prove the cause

Finish this sentence before touching the code: "It happens because `<file:line>` does X when Y, seen by Z."

- Z is a failing test of `SpeedKit`, a `Trip` with the few samples that trigger it.
- It passes? The rule is right: the fault is in what `App/Location/` gives or in what `App/Views/` draws.
- No test possible? Say why, and give the proof you have.

## 4. Fix

Where the cause is, not where it shows. A constant changed for one trip must hold for every other vehicle and test.

Then the commands of `AGENTS.md`, the page of `docs/` if a rule changed, and in `TODO.md` as `[~]` what only a trip can
confirm.

## 5. Report

For each line of step 1: the cause, the fix, what proves it, and what to look at on the next trip. Reports not fixed are
there too, with what is missing.
