import SpeedKit
import SwiftUI

/// Links the source to the screen: listens while the app is in front, and draws the reading of each second.
struct TripView: View {
    @AppStorage("vehicle") private var vehicle = Vehicle.car
    @AppStorage("windowMinutes") private var windowMinutes = 5
    @Environment(\.scenePhase) private var scenePhase
    @State private var source = SpeedSource(vehicle: .car)

    private struct Listening: Equatable {
        let vehicle: Vehicle
        let isOn: Bool
    }

    var body: some View {
        // Every second, even without a new measure: that is how a speed grows old.
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            DashboardView(
                reading: source.speedometer.reading(at: .now, window: Double(windowMinutes) * 60),
                problem: source.problem,
                unit: .ofRegion(),
                vehicle: $vehicle,
                windowMinutes: $windowMinutes
            )
        }
        .task(id: Listening(vehicle: vehicle, isOn: scenePhase != .background)) {
            guard scenePhase != .background else { return }
            // A speedometer that goes dark after 30 seconds is of no use. The system forgets it once the app is left.
            UIApplication.shared.isIdleTimerDisabled = true
            await source.follow(vehicle)
        }
    }
}
