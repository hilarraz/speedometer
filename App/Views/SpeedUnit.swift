import Foundation

/// The unit of the region of the iPhone: miles in the United States and the United Kingdom, kilometres elsewhere.
extension UnitSpeed {
    static func ofRegion(_ locale: Locale = .current) -> UnitSpeed {
        locale.measurementSystem == .metric ? .kilometersPerHour : .milesPerHour
    }

    /// Without decimals: they would show a precision that is not there.
    func digits(_ metersPerSecond: Double) -> String {
        value(metersPerSecond).formatted(.number.precision(.fractionLength(0)))
    }

    /// The whole measure in words, for VoiceOver.
    func spoken(_ metersPerSecond: Double) -> String {
        let wholeNumber = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0))
        return Measurement(value: value(metersPerSecond), unit: self)
            .formatted(.measurement(width: .wide, usage: .asProvided, numberFormatStyle: wholeNumber))
    }

    private func value(_ metersPerSecond: Double) -> Double {
        Measurement(value: metersPerSecond, unit: UnitSpeed.metersPerSecond).converted(to: self).value
    }
}
