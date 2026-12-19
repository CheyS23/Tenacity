import Foundation

/// The free power-ups a runner gets each day: one Slow and one Stop. They refill
/// the first time the app looks on a new day, and unused ones don't pile up.
enum DailySupply {
    static let perDay = 1

    private static let dayKey = "supply.day"
    private static func key(_ power: PowerUp) -> String { power == .slow ? "supply.slow" : "supply.freeze" }

    private static var today: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

    private static func refillIfNewDay() {
        let defaults = UserDefaults.standard
        guard defaults.string(forKey: dayKey) != today else { return }
        defaults.set(today, forKey: dayKey)
        defaults.set(perDay, forKey: key(.slow))
        defaults.set(perDay, forKey: key(.freeze))
    }

    /// How many free uses of this power-up are left today.
    static func charges(_ power: PowerUp) -> Int {
        refillIfNewDay()
        return UserDefaults.standard.integer(forKey: key(power))
    }

    /// Uses one up. Returns false if there were none left.
    static func spend(_ power: PowerUp) -> Bool {
        let left = charges(power)
        guard left > 0 else { return false }
        UserDefaults.standard.set(left - 1, forKey: key(power))
        return true
    }
}
