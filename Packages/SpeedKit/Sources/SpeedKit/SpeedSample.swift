import Foundation

/// One measure, as the system gives it. Nothing in it says where the user is.
public struct SpeedSample: Equatable, Sendable {
    /// When it was measured, which may be long before it is received.
    public let time: Date
    public let metersPerSecond: Double?
    /// How far the speed may be from the truth, in metres per second.
    public let accuracy: Double?
    /// The system says that the device does not move, and may send nothing more until it does.
    public let isStationary: Bool

    /// CoreLocation writes a missing value as a negative one: it becomes `nil` here.
    public init(time: Date, metersPerSecond: Double?, accuracy: Double?, isStationary: Bool = false) {
        self.time = time
        self.metersPerSecond = metersPerSecond.flatMap { $0 >= 0 ? $0 : nil }
        self.accuracy = accuracy.flatMap { $0 >= 0 ? $0 : nil }
        self.isStationary = isStationary
    }
}
