import Foundation

/// Smooths the measured speed, trusting each measure as much as its accuracy deserves: a Kalman filter with one value.
struct SpeedFilter: Sendable {
    /// A receiver never deserves a blind trust, and an accuracy of 0 would divide by 0.
    private static let bestAccuracy = 0.1

    private(set) var time: Date
    private(set) var speed: Double
    /// The square of how far `speed` may be from the truth.
    private var variance: Double

    init(time: Date, speed: Double, accuracy: Double) {
        self.time = time
        self.speed = speed
        variance = Self.varianceOfMeasure(accuracy)
    }

    /// The time must not be before the one of the last measure.
    mutating func add(speed measure: Double, accuracy: Double, at time: Date, usualAcceleration: Double) {
        let possibleChange = usualAcceleration * time.timeIntervalSince(self.time)
        variance += possibleChange * possibleChange
        let trust = variance / (variance + Self.varianceOfMeasure(accuracy))
        speed += trust * (measure - speed)
        variance *= 1 - trust
        self.time = time
    }

    private static func varianceOfMeasure(_ accuracy: Double) -> Double {
        let accuracy = max(accuracy, bestAccuracy)
        return accuracy * accuracy
    }
}
