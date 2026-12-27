/// What the user travels in: how fast it can go, and how fast its speed can change. The values are explained in
/// docs/speed/measuring.md.
public enum Vehicle: String, CaseIterable, Sendable {
    case walk, bike, car, train, boat, plane

    /// Above it, a measure is a mistake, or the vehicle is not the right one. In metres per second.
    public var highestSpeed: Double {
        switch self {
        case .walk: 45 / 3.6
        case .bike: 110 / 3.6
        case .car: 300 / 3.6
        case .train: 400 / 3.6
        case .boat: 150 / 3.6
        case .plane: 1300 / 3.6
        }
    }

    /// How much the speed changes in ordinary use: the lower, the more the filter smooths. In m/s².
    var usualAcceleration: Double {
        switch self {
        case .walk, .bike: 1
        case .car: 2.5
        case .train, .boat: 0.5
        case .plane: 2
        }
    }

    /// The hardest braking or push it can give: beyond it, a measure is a jump of the signal. In m/s².
    var strongestAcceleration: Double {
        switch self {
        case .walk: 5
        case .bike, .boat: 8
        case .car, .plane: 12
        case .train: 3
        }
    }
}
