# Speedometer: TODO

What is left to decide and to do. When an item is done, remove it and write what it does in its page, in the same change.

**Legend**: `[ ]` open · `[~]` done, waiting for a check on a real trip · `[x]` decided.

## Decisions

- [x] **iPhone only**: a Mac has no measured speed, and an estimate is not wanted.
- [x] **The minimum** is over the time in movement.
- [x] **The window** is the same for the minimum, the average and the maximum.
- [x] **Only while the app is open**: behind another app or with the screen locked, it stops measuring.
- [ ] **Recording a trip**, in debug builds only: the samples (time, speed, accuracy, no position) in a file, to replay
  in the tests. It is what the values of the vehicles are missing.

## To check on a trip

- [~] First launch on an iPhone: the question of iOS, a refusal, an approximate position, and back from the settings.
- [~] Stopped at a red light, then indoors: 0, or "Waiting for the GPS"? It depends on what iOS sends at rest.
- [~] Leaving again after a long stop: how long before the first speed.
- [~] A steady train: never 0 because the phone does not shake.
- [~] In a train, the iPhone against the window: does the speed come, and how long does it take?
- [~] A tunnel: unknown after 5 s, then right again on the way out.
- [~] Hard braking and a motorway, next to the screen of a car (which reads a few km/h high on purpose).
- [~] The largest text sizes, and VoiceOver.

## Ideas

- [ ] **The portal of the train**: behind windows that stop the satellites, the Wi-Fi of some trains gives the speed of the
  train itself (`wifi.sncf` on TGV INOUI, according to people who studied it; not documented by SNCF). It would be the
  only source there, and an exception to "no network".

## To do

- [ ] Before the App Store: the privacy manifest, for the settings kept in `UserDefaults`.
