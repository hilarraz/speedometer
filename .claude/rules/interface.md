---
paths:
  - "App/Views/**/*.swift"
  - "App/**/*.xcstrings"
---

# Interface

One screen, read at a glance, often in movement: the current speed first, everything else smaller.

- **The digits do not move**: `monospacedDigit()`, and a size at which three figures fit without shrinking.
- **No decimal on the current speed.** It would show a precision that is not there.
- **Two states to draw every time**: a speed, or unknown with its reason and what the user can do about it.
- **The unit follows the region** of the device, km/h or mph: `Measurement` and its formatter, no factor by hand.
- **Both languages in the same change**, French and English, VoiceOver labels included.
- Controls of the system, light and dark, Dynamic Type, before any drawing of our own.
- Upright, on its side and in both languages: a `#Preview` for each state.
