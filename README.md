<img src="App/Assets.xcassets/AppIcon.appiconset/icon.png" width="112" alt="Icon: a dial and its needle">

# Speedometer

A small native iPhone app that shows how fast you are moving: the current speed, and the minimum, average and maximum of
the last minutes.

- On foot, by bike, car, train, boat or plane: the vehicle sets what is believed and how much it is smoothed.
- km/h or mph, following the region of the iPhone. In French and in English.
- No number rather than a false one: without satellites, it says so.
- No network, no account, no dependency. The position is never read, only the speed.

## Run it

It needs Xcode 27, an iPhone on iOS 18 or later, and an Apple account. A free one is enough: the app then has to be
installed again every 7 days.

1. Open `Speedometer.xcodeproj` and choose your team in *Signing & Capabilities*, or write it once in
   `Signing.local.xcconfig`, which git ignores: `DEVELOPMENT_TEAM = <your team>`.
2. Change the bundle identifier if Xcode says that it is taken.
3. Choose your iPhone and run.

The speed comes from the satellites alone: try it outdoors. The windows of some trains stop the signal.

## Read more

- [How the speed is measured](docs/speed/measuring.md), and why not otherwise
- [The documentation](DOCUMENTATION.md) and [what is left to do](TODO.md)
- [AGENTS.md](AGENTS.md), the instructions of the coding agents: this app is written with Claude Code
