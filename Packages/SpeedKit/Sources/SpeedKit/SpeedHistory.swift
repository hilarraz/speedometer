import Foundation

/// The speeds shown so far, and what they give over a window. The definitions are in docs/speed/measuring.md.
struct SpeedHistory: Sendable {
    struct Point: Equatable, Sendable {
        let time: Date
        let speed: Double
        /// At rest until the next point, however late it comes.
        var isRest = false
        /// The rest ended here with a movement whose speed is unknown: what comes next is the end of a start.
        var isDeparture = false
    }

    /// Below it, the user is stopped: a receiver standing still still reads a little speed. In metres per second.
    static let movingSpeed = 0.5
    /// Longer than the longest window, so that a start or a braking cut by the window is still recognised.
    private static let keptFor: TimeInterval = 2 * 3600
    /// A speed kept for that long is a way of driving, not a step of a start or of a braking.
    private static let steadyFor: TimeInterval = 20

    private(set) var points: [Point] = []
    private let longestSilence: TimeInterval

    init(longestSilence: TimeInterval) {
        self.longestSilence = longestSilence
    }

    /// The time must be after the one of the last point.
    mutating func append(_ point: Point) {
        points.append(point)
        let oldest = point.time.addingTimeInterval(-Self.keptFor)
        let expired = points.dropFirst().prefix { $0.time < oldest }.count
        points.removeFirst(expired)
    }

    /// The rest until then was a real one, and still counts. Leaving: the device moves. Otherwise nobody listens any more,
    /// and it may do anything.
    mutating func endRest(at now: Date, isLeaving: Bool) {
        guard let last = points.last, last.isRest else { return }
        if now > last.time {
            append(.init(time: now, speed: 0, isDeparture: isLeaving))
        } else {
            points[points.count - 1].isRest = false
            points[points.count - 1].isDeparture = isLeaving
        }
    }

    /// Weighted by time. A hole in the samples counts neither as 0 nor as the last speed.
    func average(from start: Date, to end: Date) -> Double? {
        var distance = 0.0
        var duration = 0.0
        for (index, point) in points.enumerated() {
            let next = index + 1 < points.count ? points[index + 1] : nil
            guard let segmentEnd = next?.time ?? (point.isRest ? end : nil) else { continue }
            let length = segmentEnd.timeIntervalSince(point.time)
            guard length > 0, point.isRest || length <= longestSilence else { continue }

            let from = max(start, point.time)
            let to = min(end, segmentEnd)
            let covered = to.timeIntervalSince(from)
            guard covered > 0 else { continue }
            duration += covered
            guard !point.isRest, let next else { continue }
            let middle = from.timeIntervalSince(point.time) + covered / 2
            distance += covered * (point.speed + (next.speed - point.speed) * middle / length)
        }
        return duration > 0 ? distance / duration : nil
    }

    func maximum(from start: Date, to end: Date) -> Double? {
        let highest = points.filter { $0.time >= start && $0.time <= end }.map(\.speed).max()
        return highest ?? (points.last?.isRest == true ? 0 : nil)
    }

    /// The lowest speed on the way, stops left out.
    func minimum(from start: Date, to end: Date) -> Double? {
        stretches().flatMap(onTheWay).filter { $0.time >= start && $0.time <= end }.map(\.speed).min()
    }

    /// Points in movement without a stop nor a hole between them, and whether a stop is on each side.
    private struct Stretch {
        var points: [Point] = []
        let followsStop: Bool
        var precedesStop = false
    }

    private func stretches() -> [Stretch] {
        var all: [Stretch] = []
        var previous: Point?
        for point in points {
            let isStopped = point.isRest || point.speed < Self.movingSpeed
            let wasStopped = previous.map { $0.isRest || $0.speed < Self.movingSpeed } ?? false
            let isAfterHole = previous.map { point.time.timeIntervalSince($0.time) > longestSilence } ?? true
            if isStopped {
                if !wasStopped, !isAfterHole { all[all.count - 1].precedesStop = true }
            } else {
                if wasStopped || isAfterHole {
                    let isStart = previous.map { !isAfterHole || $0.isRest || $0.isDeparture } ?? false
                    all.append(Stretch(followsStop: wasStopped && isStart))
                }
                all[all.count - 1].points.append(point)
            }
            previous = point
        }
        return all
    }

    /// Without the start after a stop nor the braking before one: they go through every speed down to 0, so that each red
    /// light would bring the minimum to 2 km/h.
    private func onTheWay(_ stretch: Stretch) -> ArraySlice<Point> {
        let points = stretch.points
        let margin = min(1.5, (points.map(\.speed).max() ?? 0) / 4)
        let first = stretch.followsStop ? Self.endOfStart(points, margin: margin) : 0
        let last = stretch.precedesStop ? Self.endOfStart(points.reversed(), margin: margin) : 0
        let end = points.count - last
        return first < end ? points[first..<end] : []
    }

    /// Where the speed gets near its first peak, a peak being followed by a drop larger than the margin, or where it stops
    /// rising for a while. A braking is a start read backwards.
    private static func endOfStart(_ points: [Point], margin: Double) -> Int {
        var peak = 0.0
        for point in points {
            if point.speed < peak - margin { break }
            peak = max(peak, point.speed)
        }
        return points.indices.first { index in
            let point = points[index]
            if point.speed >= peak - margin { return true }
            let next = points[index...].prefix { abs($0.time.timeIntervalSince(point.time)) <= steadyFor }
            return next.allSatisfy { $0.speed <= point.speed + margin }
        } ?? 0
    }
}
