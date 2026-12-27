import Foundation
import Testing

@testable import SpeedKit

/// Minimum, average and maximum over the window.
struct StatisticsTests {
    /// 0 to 50 km/h, a slower passage at 30, 50 again, then the red light.
    private let betweenTwoStops =
        ramp(from: 0, to: 50, in: 10) + steady(50, for: 20) + ramp(from: 50, to: 30, in: 5) + steady(30, for: 10)
        + ramp(from: 30, to: 50, in: 5) + steady(50, for: 20) + ramp(from: 50, to: 0, in: 10)

    @Test func aRedLightIsNotTheMinimum() {
        var trip = Trip()
        trip.stop(for: 30)
        trip.drive(betweenTwoStops)
        trip.stop(for: 30)
        trip.drive(betweenTwoStops)
        trip.stop(for: 30)
        #expect(near(trip.reading().lowest, 30))
    }

    /// The start is left out up to 5.4 km/h (1.5 m/s) under the first peak.
    @Test func theMinimumOfASteadyTripIsItsSpeed() {
        var trip = Trip()
        trip.stop(for: 10)
        trip.drive(ramp(from: 0, to: 130, in: 20) + steady(130, for: 60))
        #expect(near(trip.reading().lowest, 127.3, within: 2.8))
    }

    @Test func aStartWithoutSatellitesIsStillAStart() {
        var trip = Trip(.train)
        trip.stop(for: 60)
        trip.hideSatellites(for: 20)
        trip.drive(ramp(from: 40, to: 160, in: 60) + steady(160, for: 60))
        #expect((trip.reading().lowest ?? 0) > 150)
    }

    /// Two minutes at 50 are not a start, even when nothing slower came between them and 130.
    @Test func aSteadyPassageBeforeGoingFasterIsTheMinimum() {
        var trip = Trip()
        trip.stop(for: 10)
        trip.drive(ramp(from: 0, to: 50, in: 10) + steady(50, for: 120) + ramp(from: 50, to: 130, in: 15))
        trip.drive(steady(130, for: 60))
        #expect(near(trip.reading().lowest, 47.3, within: 2.8))
    }

    @Test func theMinimumOfAWalkIsNotItsFirstStep() {
        var trip = Trip(.walk)
        trip.stop(for: 10)
        trip.drive(ramp(from: 0, to: 5, in: 4) + steady(5, for: 60))
        #expect(near(trip.reading().lowest, 4.5, within: 0.8))
    }

    @Test func thereIsNoMinimumWithoutMoving() {
        var trip = Trip()
        trip.stop(for: 60)
        #expect(trip.reading() == Reading(current: .known(0), minimum: nil, average: 0, maximum: 0))
    }

    @Test func theAverageIsWeightedByTime() {
        var trip = Trip()
        trip.drive([60])
        for _ in 0..<15 {
            trip.silence(for: 3)
            trip.drive([60])
        }
        trip.drive(ramp(from: 60, to: 120, in: 10) + steady(120, for: 50))
        // 60 s at 60, 10 s at 90 on average, 50 s at 120: (3600 + 900 + 6000) / 120. The mean of the samples is 103.
        #expect(near(trip.reading().mean, 87.5, within: 1))
    }

    @Test func aStopCountsInTheAverage() {
        var trip = Trip()
        trip.drive(steady(60, for: 61))
        trip.stop(for: 60)
        // 60 s at 60, one second to stop, 59 s at rest: (3600 + 30) / 120.
        #expect(near(trip.reading().mean, 30.25))
    }

    @Test func aStopStillCountsOnceNobodyListens() {
        var trip = Trip()
        trip.drive(steady(60, for: 61))
        trip.stop(for: 60)
        trip.speedometer.pause(at: trip.now)
        trip.silence(for: 30)
        #expect(near(trip.reading().mean, 30.25))
    }

    /// The minutes at rest are at 0, even when the next measure is a fast one.
    @Test func leavingAfterALongStopDoesNotRewriteTheStop() {
        var trip = Trip()
        trip.stop(for: 240)
        trip.drive([20])
        #expect(near(trip.reading().mean, 0, within: 0.1))
    }

    @Test func aTunnelIsNotCountedInTheAverage() {
        var trip = Trip()
        trip.drive(steady(100, for: 30))
        trip.silence(for: 60)
        trip.drive(steady(60, for: 10))
        // 29 s at 100 and 9 s at 60: (2900 + 540) / 38. With the minute of the tunnel it would be 84.
        #expect(near(trip.reading().mean, 90.5))
    }

    @Test func theWindowForgetsWhatIsOlder() {
        var trip = Trip()
        trip.drive(steady(120, for: 120) + ramp(from: 120, to: 80, in: 10) + steady(80, for: 70))
        #expect(near(trip.reading(minutes: 5).highest, 120))
        let lastMinute = trip.reading(minutes: 1)
        #expect(near(lastMinute.highest, 80) && near(lastMinute.mean, 80) && near(lastMinute.lowest, 80))
    }

    @Test func aStartCutByTheWindowIsStillAStart() {
        var trip = Trip()
        trip.stop(for: 10)
        trip.drive(ramp(from: 0, to: 100, in: 40) + steady(100, for: 40))
        #expect((trip.reading(minutes: 1).lowest ?? 0) > 90)
    }

    @Test func theMaximumIsASpeedThatWasShown() {
        var trip = Trip()
        var shown: [Double] = []
        for speed in ramp(from: 20, to: 90, in: 20) + ramp(from: 90, to: 40, in: 20) {
            trip.drive([speed], accuracy: 1)
            shown.append(trip.reading().speed ?? 0)
        }
        #expect(near(trip.reading().highest, shown.max() ?? 0, within: 0.001))
    }

    @Test(arguments: Vehicle.allCases) func theFiguresAreInOrder(vehicle: Vehicle) throws {
        var random = SeededGenerator(state: 7)
        var trip = Trip(vehicle)
        trip.drive((0..<600).map { _ in Double.random(in: 8...16, using: &random) }, accuracy: 1)
        let reading = trip.reading()
        let (lowest, mean, highest) = try (
            #require(reading.lowest), #require(reading.mean), #require(reading.highest)
        )
        #expect(lowest <= mean && mean <= highest)
    }

    @Test func changingTheVehicleKeepsTheFigures() {
        var trip = Trip(.bike)
        trip.drive(steady(25, for: 60))
        let before = trip.reading()
        trip.speedometer.change(to: .train)
        #expect(trip.reading() == before)
    }

    /// Two hours are kept, whatever the length of the trip; a rest is kept as long as it lasts.
    @Test func aLongTripDoesNotGrowForEver() {
        var history = SpeedHistory(longestSilence: 5)
        for second in 0..<10_000 {
            history.append(.init(time: Trip.start.addingTimeInterval(Double(second)), speed: 20))
        }
        #expect(history.points.count <= 7202)
        var trip = Trip()
        trip.stop(for: 3 * 3600)
        #expect(near(trip.reading().mean, 0))
    }
}
