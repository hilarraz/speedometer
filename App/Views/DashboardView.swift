import SpeedKit
import SwiftUI

/// The one screen: the current speed first, the figures of the window under it, or beside it when the iPhone is on its side.
struct DashboardView: View {
    let reading: Reading
    let problem: LocationProblem?
    let unit: UnitSpeed
    @Binding var vehicle: Vehicle
    @Binding var windowMinutes: Int

    @Environment(\.verticalSizeClass) private var height

    var body: some View {
        let layout = height == .compact ? AnyLayout(HStackLayout(spacing: 32)) : AnyLayout(VStackLayout(spacing: 24))
        layout {
            CurrentSpeedView(current: reading.current, problem: problem, unit: unit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack(spacing: 24) {
                FiguresView(reading: reading, unit: unit, windowMinutes: $windowMinutes)
                VehiclePicker(vehicle: $vehicle)
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
    }
}

/// The speed, or why there is none.
private struct CurrentSpeedView: View {
    let current: Reading.Current
    let problem: LocationProblem?
    let unit: UnitSpeed

    @Environment(\.openURL) private var openURL
    @ScaledMetric(relativeTo: .largeTitle) private var size = 150
    /// Three figures fit up to there: larger, the number would shrink when passing from 99 to 100.
    private static let largestSize = 170.0

    var body: some View {
        VStack(spacing: 8) {
            Text(speed.map(unit.digits) ?? "–")
                .font(.system(size: min(size, Self.largestSize), weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .foregroundStyle(speed == nil ? .secondary : .primary)
                .accessibilityLabel(speed.map { Text(unit.spoken($0)) } ?? Text("Speed unknown"))
            if speed == nil {
                Text(explanation)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                if problem == .denied || problem == .approximate {
                    Button("Open Settings", action: openSettings)
                        .buttonStyle(.bordered)
                }
            } else {
                Text(unit.symbol)
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
    }

    private var speed: Double? {
        if case .known(let speed) = current { speed } else { nil }
    }

    private func openSettings() {
        guard let settings = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(settings)
    }

    private var explanation: LocalizedStringKey {
        switch problem {
        case .denied: "Location access is off for this app."
        case .turnedOff: "Location Services are off on this iPhone."
        case .restricted: "Location access is restricted on this iPhone."
        case .approximate: "The speed needs your precise location."
        case nil where current == .tooFastForVehicle: "Too fast for this vehicle. Choose another one."
        case nil where current == .weakSignal: "GPS signal too weak. Move your iPhone close to a window."
        case nil: "Waiting for the GPS…"
        }
    }
}

/// Minimum, average and maximum, and the window they are over.
private struct FiguresView: View {
    let reading: Reading
    let unit: UnitSpeed
    @Binding var windowMinutes: Int

    var body: some View {
        VStack(spacing: 12) {
            Picker("Period", selection: $windowMinutes) {
                ForEach([1, 5, 15, 30, 60], id: \.self) { Text("Last \($0) min").tag($0) }
            }
            .pickerStyle(.menu)
            HStack {
                figure("Min", reading.minimum)
                figure("Average", reading.average)
                figure("Max", reading.maximum)
            }
        }
    }

    private func figure(_ title: LocalizedStringKey, _ speed: Double?) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            Text(speed.map(unit.digits) ?? "–")
                .font(.system(.title, design: .rounded, weight: .medium))
                .monospacedDigit()
                .accessibilityLabel(speed.map { Text(unit.spoken($0)) } ?? Text("Speed unknown"))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

private struct VehiclePicker: View {
    @Binding var vehicle: Vehicle

    var body: some View {
        Picker("Vehicle", selection: $vehicle) {
            ForEach(Vehicle.allCases, id: \.self) { vehicle in
                Image(systemName: vehicle.symbol).accessibilityLabel(Text(vehicle.name)).tag(vehicle)
            }
        }
        .pickerStyle(.segmented)
    }
}

extension Vehicle {
    fileprivate var symbol: String {
        switch self {
        case .walk: "figure.walk"
        case .bike: "bicycle"
        case .car: "car.fill"
        case .train: "tram.fill"
        case .boat: "ferry.fill"
        case .plane: "airplane"
        }
    }

    fileprivate var name: LocalizedStringKey {
        switch self {
        case .walk: "On foot"
        case .bike: "Bike"
        case .car: "Car"
        case .train: "Train"
        case .boat: "Boat"
        case .plane: "Plane"
        }
    }
}

#Preview("Speed") {
    DashboardView(
        reading: Reading(current: .known(36.2), minimum: 13.9, average: 27.4, maximum: 37.1), problem: nil,
        unit: .kilometersPerHour, vehicle: .constant(.car), windowMinutes: .constant(5))
}

#Preview("Unknown") {
    DashboardView(
        reading: Reading(current: .noSignal, minimum: 55, average: 72, maximum: 88), problem: nil,
        unit: .kilometersPerHour, vehicle: .constant(.train), windowMinutes: .constant(15))
}

#Preview("Weak signal") {
    DashboardView(
        reading: Reading(current: .weakSignal), problem: nil, unit: .kilometersPerHour, vehicle: .constant(.train),
        windowMinutes: .constant(5))
}

#Preview("Permission refused") {
    DashboardView(
        reading: Reading(current: .noSignal), problem: .denied, unit: .milesPerHour, vehicle: .constant(.walk),
        windowMinutes: .constant(5))
}
