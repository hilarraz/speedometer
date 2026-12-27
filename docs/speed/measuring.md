# Measuring a speed

Where the speed comes from, which measures are believed, what the choice of a vehicle changes, and how the minimum, the
average and the maximum are defined.

## The one source

`CLLocation.speed`, in m/s, with `speedAccuracy`, about once a second through `CLLocationUpdate.liveUpdates`. The receiver
measures it from the shift in frequency of the satellite signals, not from two positions: under an open sky it is right
even where the position is several metres off. **The position is never read.**

What is not used, and why:

- **Two positions and the time between them.** Their uncertainties end up in the speed: `sqrt(a1² + a2²) / time`. When
  the measured speed is missing, positions come from Wi-Fi: at 65 m, that is ± 33 km/h over 10 s and ± 5.5 km/h over a
  minute.
- **Adding up the acceleration.** Held 1° off, a phone reads 0.17 m/s² that does not exist: 37 km/h of error after a
  minute.

**In a train**, the coating of the windows can stop the satellites. The iPhone then falls back on the cell towers: a
position 2 to 3 km off every few seconds, and a speed of -1. `CLLocationManager` at its best accuracy does no better than
`CLLocationUpdate`, and 4G or 5G changes nothing: the towers give no speed.

A Mac has no satellite receiver, and so no measured speed to expect: the app is for the iPhone only.

## From a measure to the number shown

`Speedometer#receive`, in this order:

1. **At rest.** The system says `stationary`: the speed is 0 and stays so without new measures, since it may send none
   until the device moves. Unless the same update holds a usable measure of a movement: a train at a steady speed hardly
   shakes. The next update that does not say `stationary` ends the rest, even without a speed or with one too fast for the
   vehicle: a train leaves without satellites too.
2. **Refused**: no speed or no accuracy (CoreLocation writes them negative), an accuracy worse than 5 m/s, a measure
   more than 5 s old when it arrives, or not newer than the last one.
3. **Too fast for the vehicle**: refused, and the screen says to choose another one.
4. **A jump**: a change that neither [the strongest acceleration](#what-the-vehicle-changes) of the vehicle nor three
   times the accuracy can explain.
5. **Smoothed**, trusting each measure as much as its accuracy deserves. A Kalman filter with one value, the speed:

   ```
   p = p + (a × dt)²            the speed may have changed since: a is the usual acceleration of the vehicle
   k = p / (p + accuracy²)      how much to trust this measure, from 0 to 1
   v = v + k × (measure - v)
   p = (1 - k) × p
   ```

After 5 s without a good measure the speed is unknown, not 0: a tunnel is not a stop. The filter then starts again from
the next measure, so a wrong refusal never lasts longer than that.

When the system keeps answering without a speed for 15 s, the satellites are out of reach, and the screen says to move the
iPhone close to a window.

An accuracy better than 0.1 m/s is taken as 0.1: no receiver deserves a blind trust, and 0 would divide by 0.

## What the vehicle changes

It is no magic: under an open sky, the measured speed is as good without it. It helps when the signal is poor.

| Vehicle | Configuration of CoreLocation | Highest speed | Usual acceleration | Strongest |
|---|---|---|---|---|
| Walk, run | `fitness` | 45 km/h | 1 m/s² | 5 m/s² |
| Bike | `otherNavigation` | 110 km/h | 1 m/s² | 8 m/s² |
| Car, motorbike | `automotiveNavigation`, which expects a road network | 300 km/h | 2.5 m/s² | 12 m/s² |
| Train | `otherNavigation`, the one Apple names for trains | 400 km/h | 0.5 m/s² | 3 m/s² |
| Boat | `maritime` from iOS 27, `otherNavigation` before | 150 km/h | 0.5 m/s² | 8 m/s² |
| Plane | `airborne` | 1300 km/h | 2 m/s² | 12 m/s² |

These are starting values, to correct on real trips. The usual acceleration matters most: a train changes speed slowly, so
the filter can smooth a lot; a car brakes hard, so it must follow. With the value of the train, a car braking hard is
shown up to 17 km/h too fast (simulated, one measure a second).

Changing the vehicle midway starts the filter again and keeps the figures.

## Minimum, average, maximum

All three over the same window, the last x minutes, on the smoothed speed: the maximum is a speed the user has seen.

- **Average**: weighted by time, since the measures do not come at a steady pace. A stop counts as 0. A hole of more than
  5 s does not count at all, neither as 0 nor as the last speed.
- **Minimum**: the lowest speed on the way, stops left out, with the braking before a stop and the start after it. Those
  go through every speed down to 0, so that each red light would bring the minimum to 2 km/h.
  - Stopped is under 0.5 m/s (1.8 km/h).
  - The start ends, and the braking begins, close to the nearest peak: 1.5 m/s under it, or a quarter of the highest
    speed when that is less. Or earlier, where the speed stays within that margin for 20 s: five minutes at 50 before
    going to 130 are part of the way.
  - Two hours are kept, twice the longest window, so that a start cut by the window is still known as one.
  - While braking, nobody knows yet that it will be a stop: the minimum follows, then goes back up once stopped.
- **No figure rather than a false one**: no minimum before moving, no average before two measures.

## Permission

- `NSLocationWhenInUseUsageDescription`, in both languages in `App/InfoPlist.xcstrings`.
- The user can give an **approximate** position. It is then kilometres off, up to 20 minutes old, and gives no speed: the
  screen says so.
- The app listens only while it is in front. Behind another app, it stops, and the average has a hole.

## Trying without moving

`xcrun simctl location booted start --speed=30 48.85,2.35 48.95,2.35` moves the iPhone simulator at 30 m/s. It has no
noise, tunnel or lost signal: it proves the wiring, not the filter.
