import Foundation

@testable import SpeedKit

/// A trip written second by second, received without delay.
struct Trip {
    static let start = Date(timeIntervalSinceReferenceDate: 0)

    var speedometer: Speedometer
    private(set) var second = 0.0

    init(_ vehicle: Vehicle = .car) {
        speedometer = Speedometer(vehicle: vehicle)
    }

    var now: Date { Self.start.addingTimeInterval(second) }

    /// One measure a second, in km/h.
    mutating func drive(_ speeds: [Double], accuracy: Double = 0.1) {
        for speed in speeds {
            second += 1
            speedometer.receive(.init(time: now, metersPerSecond: speed / 3.6, accuracy: accuracy), at: now)
        }
    }

    /// The system says the device is at rest, then goes quiet.
    mutating func stop(for seconds: Double) {
        second += 1
        speedometer.receive(.init(time: now, metersPerSecond: nil, accuracy: nil, isStationary: true), at: now)
        second += seconds - 1
    }

    /// What an iPhone gives behind the windows of a train: a position from the cell towers every few seconds, no speed.
    mutating func hideSatellites(for seconds: Int) {
        for _ in 0..<seconds {
            second += 1
            guard second.truncatingRemainder(dividingBy: 4) == 0 else { continue }
            speedometer.receive(.init(time: now, metersPerSecond: -1, accuracy: -1), at: now)
        }
    }

    mutating func silence(for seconds: Double) {
        second += seconds
    }

    func reading(minutes: Double = 5) -> Reading {
        speedometer.reading(at: now, window: minutes * 60)
    }
}

extension Reading {
    /// The current speed in km/h.
    var speed: Double? {
        if case .known(let speed) = current { speed * 3.6 } else { nil }
    }
    var lowest: Double? { minimum.map { $0 * 3.6 } }
    var mean: Double? { average.map { $0 * 3.6 } }
    var highest: Double? { maximum.map { $0 * 3.6 } }
}

/// Whether both are there and close, in km/h.
func near(_ value: Double?, _ expected: Double, within tolerance: Double = 0.5) -> Bool {
    value.map { abs($0 - expected) <= tolerance } ?? false
}

func steady(_ speed: Double, for seconds: Int) -> [Double] {
    Array(repeating: speed, count: seconds)
}

func ramp(from start: Double, to end: Double, in seconds: Int) -> [Double] {
    (1...seconds).map { start + (end - start) * Double($0) / Double(seconds) }
}
