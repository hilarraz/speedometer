---
paths:
  - "App/Location/**/*.swift"
  - "Packages/SpeedKit/Sources/**/*.swift"
---

# Speed

Read `docs/speed/measuring.md` whole first: the source, the steps, the vehicles and the figures are there. What
gets forgotten most:

- **Unknown is not 0.** No sample, a tunnel, a permission refused: the speed is `nil`, and the screen says it.
- **No estimate**: without a measured speed there is no speed. Nothing is worked out from positions.
- **Two samples are never one second apart.** Every formula uses the real time between them, and holds with 0 s, with
  60 s and with two samples in the wrong order.
- **The time is the one of the sample** (`timestamp`), not the one of its arrival: the first one is often old.
- **A constant is in the page too**, with its reason: change both. A value tuned until one trip looks right is wrong on
  the next.
- **At rest, no news is normal**: a rest lasts until the next update, speed or not, or until `Speedometer#pause` when
  nobody listens.
