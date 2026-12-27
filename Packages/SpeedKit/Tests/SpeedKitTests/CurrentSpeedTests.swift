import Foundation
import Testing

@testable import SpeedKit

/// The current speed: which measures are shown, which are refused, and when it is unknown.
struct CurrentSpeedTests {
    @Test func nothingIsKnownBeforeTheFirstMeasure() {
        #expect(Trip().reading() == Reading(current: .noSignal))
    }

    @Test(arguments: Vehicle.allCases) func aSteadySpeedIsShownAsItIs(vehicle: Vehicle) {
        var trip = Trip(vehicle)
        trip.drive(steady(30, for: 20))
        #expect(near(trip.reading().speed, 30, within: 0.01))
    }

    @Test func aMissingSpeedIsNotZero() {
        var trip = Trip()
        trip.speedometer.receive(.init(time: trip.now, metersPerSecond: -1, accuracy: -1), at: trip.now)
        #expect(trip.reading().current == .noSignal)
    }

    @Test func aSpeedOfNoKnownAccuracyIsRefused() {
        var trip = Trip()
        trip.speedometer.receive(.init(time: trip.now, metersPerSecond: 20, accuracy: -1), at: trip.now)
        #expect(trip.reading().current == .noSignal)
    }

    @Test func aSpeedTooUncertainIsRefused() {
        var trip = Trip()
        trip.drive([50], accuracy: 6)
        #expect(trip.reading().current == .noSignal)
    }

    @Test func aTunnelMakesTheSpeedUnknown() {
        var trip = Trip()
        trip.drive(steady(90, for: 10))
        trip.silence(for: 5)
        #expect(near(trip.reading().speed, 90))
        trip.silence(for: 1)
        #expect(trip.reading().current == .noSignal)
    }

    /// Seen in a train: positions 2 km off and no speed. Waiting is not the answer, moving the iPhone is.
    @Test func satellitesOutOfReachAreSaidAfterAWhile() {
        var trip = Trip(.train)
        trip.hideSatellites(for: 12)
        #expect(trip.reading().current == .noSignal)
        trip.hideSatellites(for: 12)
        #expect(trip.reading().current == .weakSignal)
        trip.drive([250])
        #expect(near(trip.reading().speed, 250))
    }

    @Test func aWeakSignalIsForgottenWhenNobodyListens() {
        var trip = Trip(.train)
        trip.hideSatellites(for: 60)
        trip.speedometer.pause(at: trip.now)
        #expect(trip.reading().current == .noSignal)
    }

    @Test func aDeviceAtRestStaysAtZeroWithoutNewMeasures() {
        var trip = Trip()
        trip.drive(steady(50, for: 10))
        trip.stop(for: 300)
        #expect(trip.reading().current == .known(0))
    }

    /// An update that no longer says "at rest" ends the rest, even without a speed.
    @Test func leavingAStationWithoutSatellitesIsNotZero() {
        var trip = Trip(.train)
        trip.stop(for: 60)
        trip.hideSatellites(for: 30)
        #expect(trip.reading().current == .weakSignal)
    }

    @Test func leavingTooFastForTheVehicleIsNotZero() {
        var trip = Trip(.walk)
        trip.stop(for: 60)
        trip.drive(steady(100, for: 10))
        #expect(trip.reading().current == .tooFastForVehicle)
    }

    /// The position of a device at rest may be the one of its last drive.
    @Test(arguments: [(-60.0, 0.5), (0, 20), (0, -1)]) func anUnusableSpeedDoesNotDenyARest(
        age: Double, accuracy: Double
    ) {
        var trip = Trip()
        trip.speedometer.receive(
            .init(time: trip.now.addingTimeInterval(age), metersPerSecond: 30, accuracy: accuracy, isStationary: true),
            at: trip.now)
        trip.silence(for: 60)
        #expect(trip.reading().current == .known(0))
    }

    @Test func aRestIsForgottenWhenNobodyListens() {
        var trip = Trip()
        trip.stop(for: 60)
        trip.speedometer.pause(at: trip.now)
        trip.silence(for: 6)
        #expect(trip.reading().current == .noSignal)
    }

    /// A train at a steady speed shakes little: its own measure is a better witness than the word of the system.
    @Test func aDeviceSaidAtRestButMeasuredMovingIsMoving() {
        var trip = Trip(.train)
        trip.speedometer.receive(
            .init(time: trip.now, metersPerSecond: 80, accuracy: 0.5, isStationary: true), at: trip.now)
        #expect(near(trip.reading().speed, 288))
    }

    @Test func anOldMeasureIsRefusedWhenItArrives() {
        var trip = Trip()
        trip.silence(for: 60)
        trip.speedometer.receive(.init(time: Trip.start, metersPerSecond: 20, accuracy: 0.5), at: trip.now)
        #expect(trip.reading().current == .noSignal)
    }

    @Test func measuresAtTheSameTimeOrInTheWrongOrderChangeNothing() {
        var trip = Trip()
        trip.drive(steady(50, for: 10))
        let before = trip.reading()
        for late in [0.0, 3] {
            let time = trip.now.addingTimeInterval(-late)
            trip.speedometer.receive(.init(time: time, metersPerSecond: 20, accuracy: 0.1), at: trip.now)
        }
        #expect(trip.reading() == before)
    }

    @Test func aJumpOfTheSignalIsNeitherShownNorTheMaximum() {
        var trip = Trip()
        trip.drive(steady(50, for: 10) + [170] + steady(50, for: 3))
        #expect(near(trip.reading().speed, 50))
        #expect(near(trip.reading().highest, 50))
    }

    /// 8 m/s² from 130 km/h, the hardest a car does: it is late by less than 5 km/h.
    @Test func anEmergencyBrakingIsFollowed() {
        var trip = Trip()
        trip.drive(steady(130, for: 10))
        for speed in [101.2, 72.4, 43.6, 14.8] {
            trip.drive([speed], accuracy: 0.5)
            #expect(near(trip.reading().speed, speed, within: 5))
        }
    }

    @Test func tooFastForTheVehicleIsSaidAndCuredByChangingIt() {
        var trip = Trip(.walk)
        trip.drive(steady(100, for: 10))
        #expect(trip.reading().current == .tooFastForVehicle)
        trip.speedometer.change(to: .car)
        trip.drive([100])
        #expect(near(trip.reading().speed, 100))
    }

    /// Accuracies of 0 come from simulated positions.
    @Test func aPerfectAccuracyBreaksNothing() {
        var trip = Trip()
        trip.drive([50, 51, 52], accuracy: 0)
        #expect(near(trip.reading().speed, 52))
    }

    @Test func aPoorSignalIsSmoothed() {
        var random = SeededGenerator(state: 1)
        let speeds = (0..<120).map { _ in 200 + Double.random(in: -10...10, using: &random) }
        var trip = Trip(.train)
        trip.drive(speeds, accuracy: 10 / 3.6)
        #expect(near(trip.reading().speed, 200, within: 6))
        #expect(near(trip.reading().mean, 200, within: 3))
    }
}

/// The same draws at every run (SplitMix64).
struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}
