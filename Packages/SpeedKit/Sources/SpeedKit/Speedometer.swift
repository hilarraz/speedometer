import Foundation

/// What to show at one moment. Speeds are in metres per second; a missing one is unknown, never 0.
public struct Reading: Equatable, Sendable {
    public enum Current: Equatable, Sendable {
        case known(Double)
        /// No measure good enough for a few seconds: a tunnel, or the very start.
        case noSignal
        /// The system answers, but has had no speed to give for a while: the satellites are out of reach.
        case weakSignal
        /// The measures are too fast for the vehicle chosen.
        case tooFastForVehicle
    }

    public let current: Current
    public let minimum: Double?
    public let average: Double?
    public let maximum: Double?

    public init(current: Current, minimum: Double? = nil, average: Double? = nil, maximum: Double? = nil) {
        self.current = current
        self.minimum = minimum
        self.average = average
        self.maximum = maximum
    }
}

/// Turns the measures of the system into what to show. It never reads the clock, so that a test can replay a trip.
public struct Speedometer: Sendable {
    /// Without a measure for that long, the speed is unknown. They normally come every second.
    static let longestSilence: TimeInterval = 5
    /// A measure less accurate than that says too little to be shown. In metres per second.
    static let worstAccuracy = 5.0
    /// A receiver needs some time to find the satellites: before that, there is nothing to worry about.
    static let patience: TimeInterval = 15

    public private(set) var vehicle: Vehicle
    private var filter: SpeedFilter?
    private var history = SpeedHistory(longestSilence: longestSilence)
    private var lastTooFast: Date?
    /// The first update without a usable speed since the last good one.
    private var withoutSpeedSince: Date?

    public init(vehicle: Vehicle) {
        self.vehicle = vehicle
    }

    public mutating func receive(_ sample: SpeedSample, at now: Date) {
        let measure = usableMeasure(of: sample, at: now)
        if sample.isStationary, (measure?.speed ?? 0) < SpeedHistory.movingSpeed {
            rest(at: now)
        } else if let measure {
            withoutSpeedSince = nil
            move(at: measure.speed, accuracy: measure.accuracy, time: sample.time)
        } else {
            withoutSpeedSince = withoutSpeedSince ?? now
            history.endRest(at: now, isLeaving: true)
        }
    }

    /// Nothing when the measure is too old, too uncertain, or missing.
    private func usableMeasure(of sample: SpeedSample, at now: Date) -> (speed: Double, accuracy: Double)? {
        guard now.timeIntervalSince(sample.time) <= Self.longestSilence, let speed = sample.metersPerSecond,
            let accuracy = sample.accuracy, accuracy <= Self.worstAccuracy
        else { return nil }
        return (speed, accuracy)
    }

    /// The figures of the trip stay.
    public mutating func change(to vehicle: Vehicle) {
        self.vehicle = vehicle
        filter = nil
        lastTooFast = nil
    }

    /// To call when the measures stop being listened to: a device at rest may move without anyone telling.
    public mutating func pause(at now: Date) {
        filter = nil
        withoutSpeedSince = nil
        history.endRest(at: now, isLeaving: false)
    }

    public func reading(at now: Date, window: TimeInterval) -> Reading {
        let start = now.addingTimeInterval(-window)
        return Reading(
            current: current(at: now),
            minimum: history.minimum(from: start, to: now),
            average: history.average(from: start, to: now),
            maximum: history.maximum(from: start, to: now)
        )
    }

    private func current(at now: Date) -> Reading.Current {
        if let last = history.points.last, last.isRest || isRecent(last.time, at: now) { return .known(last.speed) }
        if let lastTooFast, isRecent(lastTooFast, at: now) { return .tooFastForVehicle }
        if let withoutSpeedSince, now.timeIntervalSince(withoutSpeedSince) >= Self.patience { return .weakSignal }
        return .noSignal
    }

    private func isRecent(_ time: Date, at now: Date) -> Bool {
        now.timeIntervalSince(time) <= Self.longestSilence
    }

    private func isNew(_ time: Date) -> Bool {
        history.points.last.map { time > $0.time } ?? true
    }

    /// The time is the one of the reception: the position of a device at rest may be old.
    private mutating func rest(at now: Date) {
        guard isNew(now) else { return }
        filter = SpeedFilter(time: now, speed: 0, accuracy: 0)
        history.append(.init(time: now, speed: 0, isRest: true))
        lastTooFast = nil
        withoutSpeedSince = nil
    }

    private mutating func move(at speed: Double, accuracy: Double, time: Date) {
        guard isNew(time) else { return }
        guard speed <= vehicle.highestSpeed else {
            lastTooFast = time
            history.endRest(at: time, isLeaving: true)
            return
        }
        if var filter, time.timeIntervalSince(filter.time) <= Self.longestSilence {
            let possibleChange = vehicle.strongestAcceleration * time.timeIntervalSince(filter.time)
            guard abs(speed - filter.speed) <= possibleChange + 3 * accuracy else { return }
            filter.add(speed: speed, accuracy: accuracy, at: time, usualAcceleration: vehicle.usualAcceleration)
            self.filter = filter
        } else {
            filter = SpeedFilter(time: time, speed: speed, accuracy: accuracy)
        }
        history.append(.init(time: time, speed: filter?.speed ?? speed))
        lastTooFast = nil
    }
}
