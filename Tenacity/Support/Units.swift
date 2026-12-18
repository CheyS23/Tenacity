import Foundation

/// Distance, pace and time formatting, for the screen and for speech.
/// Follows the phone's region: miles in the US, kilometers elsewhere.
enum Units {
    static var useMiles: Bool { Locale.current.measurementSystem == .us }
    static var metersPerUnit: Double { useMiles ? 1609.344 : 1000 }
    static var abbreviation: String { useMiles ? "mi" : "km" }

    static func unitWord(_ count: Double) -> String {
        let singular = useMiles ? "mile" : "kilometer"
        return count == 1 ? singular : singular + "s"
    }

    // MARK: Screen

    static func distance(_ meters: Double) -> String {
        String(format: "%.2f", meters / metersPerUnit)
    }

    static func goal(_ meters: Double) -> String {
        let units = meters / metersPerUnit
        let text = units == units.rounded() ? String(Int(units)) : String(format: "%.1f", units)
        return "\(text) \(abbreviation)"
    }

    static func pace(speed: Double) -> String {
        guard speed > 0.5 else { return "–:––" }
        let seconds = Int((metersPerUnit / speed).rounded())
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    static func duration(_ time: TimeInterval) -> String {
        let seconds = Int(time)
        if seconds >= 3600 {
            return String(format: "%d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
        }
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    // MARK: Speech

    static func spokenDistance(_ meters: Double) -> String {
        if !useMiles && meters < 1000 {
            let rounded = max(50, Int((meters / 50).rounded()) * 50)
            return "\(rounded) meters"
        }
        let units = ((meters / metersPerUnit) * 10).rounded() / 10
        let text = units == units.rounded() ? String(Int(units)) : String(format: "%.1f", units)
        return "\(text) \(unitWord(units))"
    }

    /// Reads naturally after "at", "to" or "holding".
    static func spokenPace(speed: Double) -> String {
        guard speed > 0.9 else { return "an easy walk" }
        let seconds = Int((metersPerUnit / speed).rounded())
        let per = useMiles ? "per mile" : "per kilometer"
        let minutes = seconds / 60
        let remainder = seconds % 60
        if remainder == 0 { return "\(minutes) minutes \(per)" }
        return "\(minutes) minutes \(remainder) \(per)"
    }
}
