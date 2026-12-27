import CoreLocation
import SpeedKit

/// Why the system gives no speed, when the user can do something about it.
enum LocationProblem: Equatable, Sendable {
    /// Refused to this app.
    case denied
    /// Location Services are off for the whole iPhone.
    case turnedOff
    /// Forbidden by a parent or a company.
    case restricted
    /// The user gives an approximate position: no speed comes with it.
    case approximate
}

/// Listens to the system and feeds the speedometer. The position is never read: only the speed, its accuracy and its time.
@MainActor @Observable
final class SpeedSource {
    private(set) var speedometer: Speedometer
    private(set) var problem: LocationProblem?
    /// The last one to listen. The one before may end after it has started, and must not undo what it has received.
    private var listener = 0

    init(vehicle: Vehicle) {
        speedometer = Speedometer(vehicle: vehicle)
    }

    /// Runs until its task is cancelled. The first call asks the user for the permission.
    func follow(_ vehicle: Vehicle) async {
        listener += 1
        let me = listener
        speedometer.pause(at: .now)
        if vehicle != speedometer.vehicle { speedometer.change(to: vehicle) }
        let session = CLServiceSession(authorization: .whenInUse)
        defer {
            session.invalidate()
            if me == listener { speedometer.pause(at: .now) }
        }
        while !Task.isCancelled {
            await listen(as: me, with: vehicle.liveConfiguration)
            try? await Task.sleep(for: .seconds(1))
        }
    }

    /// Until the task is cancelled, or the system gives up: then the speed grows old and becomes unknown by itself.
    private func listen(as me: Int, with configuration: CLLocationUpdate.LiveConfiguration) async {
        do {
            for try await update in CLLocationUpdate.liveUpdates(configuration) {
                guard me == listener else { return }
                problem = LocationProblem(update)
                if let sample = SpeedSample(update) { speedometer.receive(sample, at: .now) }
            }
        } catch {
            return
        }
    }
}

extension LocationProblem {
    fileprivate init?(_ update: CLLocationUpdate) {
        if update.authorizationDeniedGlobally {
            self = .turnedOff
        } else if update.authorizationRestricted {
            self = .restricted
        } else if update.authorizationDenied {
            self = .denied
        } else if update.accuracyLimited {
            self = .approximate
        } else {
            return nil
        }
    }
}

extension SpeedSample {
    /// An update without a location still tells something when the device is at rest, or can no longer be found. The others
    /// come while the user answers the question of the permission.
    fileprivate init?(_ update: CLLocationUpdate) {
        guard update.location != nil || update.stationary || update.locationUnavailable else { return nil }
        self.init(
            time: update.location?.timestamp ?? .now,
            metersPerSecond: update.location?.speed,
            accuracy: update.location?.speedAccuracy,
            isStationary: update.stationary
        )
    }
}

extension Vehicle {
    fileprivate var liveConfiguration: CLLocationUpdate.LiveConfiguration {
        switch self {
        case .walk: .fitness
        case .bike, .train: .otherNavigation
        case .car: .automotiveNavigation
        case .boat: if #available(iOS 27, *) { .maritime } else { .otherNavigation }
        case .plane: .airborne
        }
    }
}
