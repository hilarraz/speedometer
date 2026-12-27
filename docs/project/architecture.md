# Architecture

Where each piece of code goes.

```
Speedometer.xcodeproj          one target, iPhone, iOS 18 and later
Signing.xcconfig               the Apple team, read from a file that git ignores
App/
├── SpeedometerApp.swift       entry point
├── Location/                  the only code that imports CoreLocation: turns an update into a sample
├── Views/                     SwiftUI
├── Assets.xcassets            the icon, drawn by tools/draw-icon.swift: change the script, not the pictures
└── *.xcstrings                texts, in French and in English
Packages/SpeedKit/             the calculation: samples, filter, vehicles, figures
├── Sources/SpeedKit/
└── Tests/SpeedKitTests/
```

A file added in `App/` is in the target by itself: the project follows the folder.

## Who knows whom

`App/Views` → `App/Location` → `SpeedKit`. Never the other way.

- **`SpeedKit` imports Foundation alone.** It receives samples and gives back what to show. So the rules are tested in a
  second by `swift test` on the Mac, without a simulator, a permission or a trip. That is the only reason why its package
  names macOS.
- **`Location` decides nothing.** It copies what the system gives, invalid values included. Refusing a sample is a rule,
  and rules are in `SpeedKit`.
- **`Views` computes nothing.** `TripView` links the source to the screen; `DashboardView` only gets values, so that a
  preview can draw every state.
- **Time is a parameter.** `SpeedKit` never reads the clock: it uses the time of the samples, and a "now" it is given.
  That is what lets a test replay an hour of train at once.
